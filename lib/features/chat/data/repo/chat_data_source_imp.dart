import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/confirmed_snapshots.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/chat/data/model/chat_message_dto.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_data_source_interface.dart';

@LazySingleton(as: ChatDataSource)
class FirebaseChatDataSource implements ChatDataSource {
  const FirebaseChatDataSource(this._auth, this._firestore, this._client);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _client;

  CollectionReference<Map<String, dynamic>> _messages(String orderId) =>
      _firestore
          .collection(FirestoreCollections.orders)
          .doc(orderId)
          .collection(FirestoreCollections.messages);

  @override
  Stream<List<ChatMessage>> watchMessages(String orderId) {
    final userId = _auth.currentUser!.uid;
    return _messages(orderId)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(maxChatMessages)
        .confirmedSnapshots()
        .map((snapshot) {
          return [
            for (final doc in snapshot.docs.reversed)
              ?ChatMessageDto.fromMap(doc.id, doc.data(), userId: userId),
          ];
        });
  }

  @override
  Future<void> sendMessage(String orderId, UnsentMessage message) =>
      _client.call('sendMessage', {
        'orderId': orderId,
        'requestId': message.id,
        'text': message.text,
      }, requestId: message.id);

  @override
  Future<void> markRead(String orderId, List<String> ids) {
    final batch = _firestore.batch();
    for (final id in ids) {
      batch.update(_messages(orderId).doc(id), {
        FirestoreFields.readAt: FieldValue.serverTimestamp(),
      });
    }
    // The inbox has one entry for the chat, and none when the server is old.
    _firestore
        .collection(FirestoreCollections.notifications)
        .doc('chat_${orderId}_driver')
        .update({FirestoreFields.readAt: FieldValue.serverTimestamp()})
        .ignore();
    return batch.commit();
  }
}
