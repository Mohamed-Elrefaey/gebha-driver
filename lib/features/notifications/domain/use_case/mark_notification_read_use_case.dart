import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/repo/notifications_repo_interface.dart';

@injectable
class MarkNotificationReadUseCase {
  const MarkNotificationReadUseCase(this._repo);

  final NotificationsRepo _repo;

  Future<ResultApi<void>> call(String id) => _repo.markRead(id);
}
