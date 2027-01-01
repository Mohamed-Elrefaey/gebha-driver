import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/support/data/model/support_chat_dto.dart';

abstract final class AppNotificationDto {
  /// This app's value in the field `app` of devices and notifications. The other
  /// app has its own, because one account can use both.
  static const String app = 'driver';

  /// Null for a notification this app version cannot read.
  ///
  /// The app writes only `readAt`, so [hasPendingWrites] means that it is being
  /// marked as read. The time itself is null until the server sets it.
  static AppNotification? fromMap(
    String id,
    Map<String, dynamic> data, {
    bool hasPendingWrites = false,
  }) {
    if (data case {
      FirestoreFields.title: final String title,
      FirestoreFields.body: final String body,
      FirestoreFields.createdAt: final Timestamp createdAt,
    }) {
      // In Arabic, with the other languages under their codes. Older entries have
      // only the Arabic.
      final (shownTitle, shownBody) = switch (data[texts.localeName]) {
        {
          FirestoreFields.title: final String title,
          FirestoreFields.body: final String body,
        } =>
          (title, body),
        _ => (title, body),
      };
      return AppNotification(
        id: id,
        target: targetFromMap(data, notificationId: id),
        title: shownTitle,
        body: shownBody,
        createdAt: createdAt.toDate(),
        isRead: hasPendingWrites || data[FirestoreFields.readAt] != null,
      );
    }
    log('Skipped unreadable notification $id');
    return null;
  }

  /// Null for a message without a text to show.
  static PushMessage? fromPush(RemoteMessage message) {
    final title = message.notification?.title?.trim() ?? '';
    final body = message.notification?.body?.trim() ?? '';
    if (title.isEmpty || body.isEmpty) return null;
    return PushMessage(
      title: title,
      body: body,
      target: targetFromMap(message.data),
    );
  }

  /// Also reads the data of a push message, which adds `notificationId`.
  static NotificationTarget targetFromMap(
    Map<String, dynamic> data, {
    String? notificationId,
  }) => NotificationTarget(
    type:
        NotificationType.values.asNameMap()[data[FirestoreFields.type]] ??
        NotificationType.general,
    orderId: _id(data[FirestoreFields.orderId]),
    errandId: _id(data[FirestoreFields.errandId]),
    supportChatId: data[FirestoreFields.kind] == SupportChatDto.kind
        ? _id(data[FirestoreFields.complaintId])
        : null,
    notificationId: notificationId ?? _id(data[FirestoreFields.notificationId]),
  );

  static String? _id(Object? value) =>
      value is String && value.isNotEmpty ? value : null;
}
