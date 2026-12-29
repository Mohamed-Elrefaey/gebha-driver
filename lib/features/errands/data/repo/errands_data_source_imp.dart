import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/errands/data/model/errand_dto.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ErrandsDataSource)
class FirebaseErrandsDataSource implements ErrandsDataSource {
  const FirebaseErrandsDataSource(
    this._auth,
    this._firestore,
    this._functions,
    this._camera,
    this._uploader,
  );

  /// The rules allow 50 at most.
  static const int pageSize = 20;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _functions;
  final PhotoCamera _camera;
  final PhotoUploader _uploader;

  DocumentReference<Map<String, dynamic>> _errand(String id) =>
      _firestore.collection(FirestoreCollections.errands).doc(id);

  @override
  Stream<LivePage<Errand>> watchOpen({DateTime? after}) => _page(
    _firestore
        .collection(FirestoreCollections.errands)
        .where(FirestoreFields.status, isEqualTo: ErrandStatus.open.name),
    after,
    (errand) => ErrandDto.fromMap(errand.id, errand.data()),
  );

  @override
  Stream<LivePage<MyOffer>> watchMyOffers({DateTime? after}) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const LivePage(items: []));
    return _page(
      _firestore
          .collectionGroup(FirestoreCollections.offers)
          .where(FirestoreFields.driverId, isEqualTo: uid),
      after,
      (offer) => ErrandDto.offerFromMap(offer.data()),
    );
  }

  Stream<LivePage<T>> _page<T>(
    Query<Map<String, dynamic>> query,
    DateTime? after,
    T? Function(QueryDocumentSnapshot<Map<String, dynamic>>) read,
  ) {
    var ordered = query.orderBy(FirestoreFields.createdAt, descending: true);
    if (after != null) {
      ordered = ordered.startAfter([Timestamp.fromDate(after)]);
    }
    return ordered.limit(pageSize).snapshots().map((snapshot) {
      final docs = snapshot.docs;
      final last = docs.isEmpty
          ? null
          : docs.last.data()[FirestoreFields.createdAt];
      return LivePage(
        items: [for (final doc in docs) ?read(doc)],
        lastAt: last is Timestamp ? last.toDate() : null,
        isFull: docs.length == pageSize && last is Timestamp,
      );
    });
  }

  @override
  Stream<Errand?> watchErrand(String errandId) => _errand(errandId)
      .snapshots()
      .map((errand) {
        final data = errand.data();
        return data == null ? null : ErrandDto.fromMap(errand.id, data);
      })
      // Another driver was chosen, or it closed before anyone was: the rules
      // no longer let this driver read it.
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (error, stackTrace, sink) =>
              error is FirebaseException && error.code == 'permission-denied'
              ? sink.add(null)
              : sink.addError(error, stackTrace),
        ),
      );

  /// A query, because reading an offer that does not exist is not allowed.
  @override
  Stream<MyOffer?> watchMyOffer(String errandId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);
    return _errand(errandId)
        .collection(FirestoreCollections.offers)
        .where(FirestoreFields.driverId, isEqualTo: uid)
        .limit(1)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.isEmpty
              ? null
              : ErrandDto.offerFromMap(snapshot.docs.first.data()),
        );
  }

  @override
  Stream<ErrandContact?> watchContact(String errandId) =>
      _errand(errandId)
          .collection(FirestoreCollections.private)
          .doc(FirestorePaths.contactDocument)
          .snapshots()
          .map((contact) {
            final data = contact.data();
            return data == null ? null : ErrandDto.contactFromMap(data);
          });

  @override
  Future<void> makeOffer(OfferForm form) => _functions.call(
    'makeOffer',
    ErrandDto.offerToMap(form),
    requestId: form.errandId,
  );

  @override
  Future<void> withdrawOffer(String errandId) =>
      _call('withdrawOffer', errandId);

  @override
  Future<void> start(String errandId) => _call('startErrand', errandId);

  @override
  Future<bool> finish(
    String errandId, {
    required String photo,
    String? note,
  }) async {
    try {
      await _functions.call('finishErrand', {
        'errandId': errandId,
        'photo': photo,
        'note': ?note,
      }, requestId: errandId);
      return true;
    } catch (error) {
      if (callableDetails(error)?['reason'] == 'photo-missing') return false;
      rethrow;
    }
  }

  Future<void> _call(String name, String errandId) =>
      _functions.call(name, {'errandId': errandId}, requestId: errandId);

  @override
  Future<String?> takePhoto() => _camera.take();

  @override
  Future<String?> takeLostPhoto() => _camera.takeLost();

  @override
  Future<String> uploadProof(
    String errandId,
    String filePath, {
    void Function(double progress)? onProgress,
  }) async {
    // A new name for each try: a file is written once, and an earlier try may
    // have reached Storage.
    final path = StoragePaths.errandProof(errandId, name: newRequestId());
    await _uploader.upload(
      filePath: filePath,
      storagePath: path,
      onProgress: onProgress,
    );
    return path;
  }

  @override
  Future<ServerClock> readClock() async {
    final watch = Stopwatch()..start();
    final answer = await _functions.call(
      'serverTime',
      const {},
      requestId: 'serverTime',
    );
    if (answer['now'] case final num now) {
      // The server answered about halfway through the call.
      final halfway = watch.elapsed ~/ 2;
      return ServerClock(
        DateTime.fromMillisecondsSinceEpoch(now.toInt()),
        () => watch.elapsed - halfway,
      );
    }
    throw const FormatException('serverTime answered without the time');
  }
}
