/// What a notification is about. The names are stored as its `type`.
enum NotificationType {
  order,
  general,
  chat,
  errand,

  /// A new order that any driver can accept. Only in push messages.
  availableOrder,

  /// The admin's answer to the driver's application.
  driverReview,
}

/// What opens when the driver taps a notification.
class NotificationTarget {
  const NotificationTarget({
    required this.type,
    this.orderId,
    this.errandId,
    this.supportChatId,
    this.notificationId,
  });

  final NotificationType type;
  final String? orderId;
  final String? errandId;

  /// Of a chat with the support, which is about no order.
  final String? supportChatId;

  /// The inbox entry of a push message.
  final String? notificationId;
}
