import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';

abstract final class SupportChatDto {
  /// The `kind` of a support chat, which is a complaint about no order.
  static const String kind = 'support';
  static const String _closed = 'closed';

  /// Null for one this app version cannot read.
  static SupportChat? fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      FirestoreFields.requestId: final String requestId,
      FirestoreFields.description: final String text,
      FirestoreFields.createdAt: final Timestamp createdAt,
    }) {
      return SupportChat(
        id: id,
        requestId: requestId,
        text: text,
        isClosed: data[FirestoreFields.status] == _closed,
        createdAt: createdAt.toDate(),
      );
    }
    log('Skipped unreadable support chat $id');
    return null;
  }
}
