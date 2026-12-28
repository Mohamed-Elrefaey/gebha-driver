import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/repo/notifications_repo_interface.dart';

@injectable
class WatchUnreadCountUseCase {
  const WatchUnreadCountUseCase(this._repo);

  final NotificationsRepo _repo;

  Stream<ResultApi<int>> call() => _repo.watchUnreadCount();
}
