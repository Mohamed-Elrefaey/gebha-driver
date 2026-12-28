import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.target,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final NotificationTarget target;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
}
