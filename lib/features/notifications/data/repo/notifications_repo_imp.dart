import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/repo/notifications_data_source_interface.dart';
import 'package:gebha_driver/features/notifications/domain/repo/notifications_repo_interface.dart';

@LazySingleton(as: NotificationsRepo)
class NotificationsRepoImpl implements NotificationsRepo {
  const NotificationsRepoImpl(this._remoteDataSource);

  final NotificationsDataSource _remoteDataSource;

  @override
  Stream<ResultApi<List<AppNotification>>> watchNotifications() =>
      _remoteDataSource.watchNotifications().toResults('watchNotifications');

  @override
  Stream<ResultApi<int>> watchUnreadCount() =>
      _remoteDataSource.watchUnreadCount().toResults('watchUnreadCount');

  @override
  Future<ResultApi<void>> markRead(String id) =>
      _write('markRead', () => _remoteDataSource.markRead(id));

  @override
  Future<ResultApi<void>> markAllRead() =>
      _write('markAllRead', _remoteDataSource.markAllRead);

  Future<ResultApi<void>> _write(
    String operation,
    Future<void> Function() write,
  ) => guardApi(
    operation,
    write,
    fallback: texts.errorMarkRead,
    timeout: serverTimeout,
  );
}
