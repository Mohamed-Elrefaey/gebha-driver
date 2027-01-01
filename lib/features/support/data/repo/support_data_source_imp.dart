import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/confirmed_snapshots.dart';
import 'package:gebha_driver/features/chat/data/model/chat_message_dto.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_data_source_interface.dart';
import 'package:gebha_driver/features/support/data/model/support_chat_dto.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';
import 'package:gebha_driver/features/support/domain/repo/support_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SupportDataSource)
class FirebaseSupportDataSource implements SupportDataSource {
  const FirebaseSupportDataSource(this._auth, this._firestore, this._client);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _client;

  /// The most that the rules allow.
  static const int _maxChats = 50;
  static const int _maxNotifications = 100;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _complaints =>
      _firestore.collection(FirestoreCollections.complaints);

  /// Picked here, so that it needs no index.
  @override
  Stream<SupportChat?> watchChat() => _complaints
      .where(FirestoreFields.userId, isEqualTo: _uid)
      .where(FirestoreFields.kind, isEqualTo: SupportChatDto.kind)
      .limit(_maxChats)
      .confirmedSnapshots()
      .map(
        (snapshot) => SupportChat.currentOf([
          for (final doc in snapshot.docs)
            ?SupportChatDto.fromMap(doc.id, doc.data()),
        ]),
      );

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) {
    final userId = _uid;
    return _complaints
        .doc(chatId)
        .collection(FirestoreCollections.messages)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(maxChatMessages)
        .confirmedSnapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs.reversed)
              ?ChatMessageDto.fromMap(doc.id, doc.data(), userId: userId),
          ],
        );
  }

  @override
  Future<void> send(UnsentMessage message) => _client.call('startSupportChat', {
    'requestId': message.id,
    'text': message.text,
  }, requestId: message.id);

  @override
  Future<void> markRead(String chatId) async {
    final entries = await _firestore
        .collection(FirestoreCollections.notifications)
        .where(FirestoreFields.userId, isEqualTo: _uid)
        .where(FirestoreFields.complaintId, isEqualTo: chatId)
        .limit(_maxNotifications)
        .get();
    final batch = _firestore.batch();
    for (final entry in entries.docs) {
      if (entry.data()[FirestoreFields.readAt] != null) continue;
      batch.update(entry.reference, {
        FirestoreFields.readAt: FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
