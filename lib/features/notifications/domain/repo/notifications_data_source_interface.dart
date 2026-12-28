import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';

abstract interface class NotificationsDataSource {
  Stream<List<AppNotification>> watchNotifications();

  Stream<int> watchUnreadCount();

  Future<void> markRead(String id);

  Future<void> markAllRead();
}
