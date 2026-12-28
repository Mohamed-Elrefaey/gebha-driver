import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart';

@injectable
class WatchOpenedPushUseCase {
  const WatchOpenedPushUseCase(this._repo);

  final PushRepo _repo;

  Stream<NotificationTarget> call() => _repo.watchOpened();
}
