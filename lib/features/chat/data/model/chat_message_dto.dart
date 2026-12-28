import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';

abstract final class ChatMessageDto {
  /// Null for a message this app version cannot read.
  static ChatMessage? fromMap(
    String id,
    Map<String, dynamic> data, {
    required String userId,
  }) {
    if (data case {
      'senderId': final String senderId,
      'text': final String text,
      'createdAt': final Timestamp createdAt,
    }) {
      return ChatMessage(
        id: id,
        text: text,
        isMine: senderId == userId,
        isRead: data['readAt'] != null,
        sentAt: createdAt.toDate(),
        photo: switch (data['photo']) {
          final String path => path,
          _ => null,
        },
      );
    }
    log('Skipped unreadable message $id');
    return null;
  }
}
