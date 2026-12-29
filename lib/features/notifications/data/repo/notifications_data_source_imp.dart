import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/data/model/app_notification_dto.dart';
import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/repo/notifications_data_source_interface.dart';

@LazySingleton(as: NotificationsDataSource)
class FirebaseNotificationsDataSource implements NotificationsDataSource {
  const FirebaseNotificationsDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const int _maxShown = 50;
  static const int _maxCounted = 100;

  /// The most documents the rules allow in one read.
  static const int _batchSize = 100;

  CollectionReference<Map<String, dynamic>> get _all =>
      _firestore.collection(FirestoreCollections.notifications);

  /// Leaves out the entries of the other app, and old ones without the field.
  Query<Map<String, dynamic>> get _mine => _all
      .where(FirestoreFields.userId, isEqualTo: _auth.currentUser!.uid)
      .where(FirestoreFields.app, isEqualTo: AppNotificationDto.app);

  /// Finds only documents where `readAt` was written as null, not left out.
  Query<Map<String, dynamic>> get _unread =>
      _mine.where(FirestoreFields.readAt, isNull: true);

  static Map<String, Object> get _read => {
    FirestoreFields.readAt: FieldValue.serverTimestamp(),
  };

  /// Needs the index userId + app + createdAt.
  @override
  Stream<List<AppNotification>> watchNotifications() => _mine
      .orderBy(FirestoreFields.createdAt, descending: true)
      .limit(_maxShown)
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            ?AppNotificationDto.fromMap(
              doc.id,
              doc.data(),
              hasPendingWrites: doc.metadata.hasPendingWrites,
            ),
        ],
      );

  @override
  Stream<int> watchUnreadCount() => _unread
      .limit(_maxCounted)
      .snapshots()
      .map((snapshot) => snapshot.docs.length);

  @override
  Future<void> markRead(String id) => _all.doc(id).update(_read);

  @override
  Future<void> markAllRead() async {
    QuerySnapshot<Map<String, dynamic>> unread;
    do {
      unread = await _unread.limit(_batchSize).get();
      if (unread.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final doc in unread.docs) {
        batch.update(doc.reference, _read);
      }
      await batch.commit();
    } while (unread.docs.length == _batchSize);
  }
}
