import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';

/// A push message that arrived while the app is open.
class PushMessage {
  const PushMessage({
    required this.title,
    required this.body,
    required this.target,
  });

  final String title;
  final String body;
  final NotificationTarget target;
}
