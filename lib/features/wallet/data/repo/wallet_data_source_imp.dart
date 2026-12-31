import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/confirmed_snapshots.dart';
import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/core/utils/cairo_time.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/data/model/earnings_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/wallet_request_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/wallet_settings_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/ledger_entry_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/wallet_dto.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_data_source_interface.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: WalletDataSource)
class FirebaseWalletDataSource implements WalletDataSource {
  const FirebaseWalletDataSource(
    this._auth,
    this._firestore,
    this._functions,
    this._camera,
    this._uploader,
  );

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _functions;
  final PhotoCamera _camera;
  final PhotoUploader _uploader;

  /// The rules allow 50 at most.
  static const int pageSize = 20;

  @override
  Stream<Wallet> watchWallet() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const Wallet());
    return _firestore
        .collection(FirestoreCollections.wallets)
        .doc(uid)
        .snapshots(includeMetadataChanges: true)
        // Offline, a wallet that was never loaded looks like an empty one.
        .where((snapshot) => snapshot.exists || !snapshot.metadata.isFromCache)
        .map((snapshot) => WalletDto.fromMap(snapshot.data()));
  }

  @override
  Stream<List<LedgerEntry>> watchFrozen() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return _firestore
        .collection(FirestoreCollections.ledgerStates)
        .where(FirestoreFields.walletId, isEqualTo: uid)
        .where(FirestoreFields.status, isEqualTo: 'frozen')
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(frozenLimit)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              ?LedgerEntryDto.frozenFromMap(doc.id, doc.data()),
          ],
        );
  }

  @override
  Stream<LivePage<LedgerEntry>> watchLedger({DateTime? from, DateTime? after}) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const LivePage(items: []));
    var query = _firestore
        .collection(FirestoreCollections.ledger)
        .where(FirestoreFields.walletId, isEqualTo: uid);
    if (from != null) {
      query = query.where(
        FirestoreFields.createdAt,
        isGreaterThanOrEqualTo: Timestamp.fromDate(from),
      );
    }
    return _page(
      query.orderBy(FirestoreFields.createdAt, descending: true),
      after,
    );
  }

  @override
  Stream<LivePage<LedgerEntry>> watchSettled(
    String settlementId, {
    DateTime? after,
  }) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const LivePage(items: []));
    // The status and this order let Firestore join two of its indexes.
    final query = _firestore
        .collection(FirestoreCollections.ledgerStates)
        .where(FirestoreFields.walletId, isEqualTo: uid)
        .where(FirestoreFields.status, isEqualTo: 'inSettlement')
        .where(FirestoreFields.settlementId, isEqualTo: settlementId)
        .orderBy(FirestoreFields.createdAt);
    return _page(query, after);
  }

  @override
  Stream<WalletSettings> watchSettings() => _firestore
      .doc(FirestorePaths.walletSettings)
      .confirmedSnapshots()
      .map((snapshot) => WalletSettingsDto.fromMap(snapshot.data()));

  @override
  Stream<List<WalletRequest>> watchRequests() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return _firestore
        .collection(FirestoreCollections.walletRequests)
        .where(FirestoreFields.walletId, isEqualTo: uid)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(requestsLimit)
        .confirmedSnapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              ?WalletRequestDto.fromMap(doc.id, doc.data()),
          ],
        );
  }

  @override
  Future<Earnings> getEarnings({
    required DateTime from,
    required DateTime to,
  }) async {
    final days = (from: serverDay(from), to: serverDay(to));
    return EarningsDto.fromMap(
      await _functions.call('getMyEarnings', {
        'from': days.from,
        'to': days.to,
      }, requestId: '${days.from} ${days.to}'),
    );
  }

  @override
  Future<String?> takePhoto({required bool fromGallery}) =>
      fromGallery ? _camera.pick() : _camera.take();

  @override
  Future<String?> takeLostPhoto() => _camera.takeLost();

  @override
  Future<String> uploadProof(
    String filePath, {
    void Function(double progress)? onProgress,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw FirebaseAuthException(code: 'user-not-found');
    // A new name for each try: a file is written once, and an earlier try may
    // have reached Storage.
    final path = StoragePaths.walletRequest(uid, name: newRequestId());
    await _uploader.upload(
      filePath: filePath,
      storagePath: path,
      onProgress: onProgress,
    );
    return path;
  }

  @override
  Future<DepositAnswer> requestDeposit(DepositForm form) async {
    try {
      await _functions.call(
        'requestMyDeposit',
        WalletRequestDto.toMap(form),
        requestId: form.id,
      );
      return DepositAnswer.saved;
    } catch (error) {
      if (WalletRequestDto.refusalOf(error) case final refusal?) return refusal;
      rethrow;
    }
  }

  /// A page of [query], which is sorted by `createdAt`.
  Stream<LivePage<LedgerEntry>> _page(
    Query<Map<String, dynamic>> query,
    DateTime? after,
  ) {
    final page = after == null
        ? query
        : query.startAfter([Timestamp.fromDate(after)]);
    return page.limit(pageSize).snapshots().map((snapshot) {
      final docs = snapshot.docs;
      final last = docs.isEmpty
          ? null
          : docs.last.data()[FirestoreFields.createdAt];
      return LivePage(
        items: [
          for (final doc in docs) ?LedgerEntryDto.fromMap(doc.id, doc.data()),
        ],
        lastAt: last is Timestamp ? last.toDate() : null,
        isFull: docs.length == pageSize && last is Timestamp,
      );
    });
  }
}
