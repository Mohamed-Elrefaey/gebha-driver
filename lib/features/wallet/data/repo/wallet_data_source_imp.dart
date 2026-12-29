import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/data/model/ledger_entry_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/wallet_dto.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_data_source_interface.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: WalletDataSource)
class FirebaseWalletDataSource implements WalletDataSource {
  const FirebaseWalletDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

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
