import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/repo/notifications_repo_interface.dart';

@injectable
class WatchNotificationsUseCase {
  const WatchNotificationsUseCase(this._repo);

  final NotificationsRepo _repo;

  Stream<ResultApi<List<AppNotification>>> call() => _repo.watchNotifications();
}
