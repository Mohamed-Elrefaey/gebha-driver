import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';

/// The streams send nothing more after an [AppError].
abstract interface class NotificationsRepo {
  /// Newest first.
  Stream<ResultApi<List<AppNotification>>> watchNotifications();

  /// Exact up to 100.
  Stream<ResultApi<int>> watchUnreadCount();

  Future<ResultApi<void>> markRead(String id);

  Future<ResultApi<void>> markAllRead();
}
