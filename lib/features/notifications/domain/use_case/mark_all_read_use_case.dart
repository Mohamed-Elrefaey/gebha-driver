import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/repo/notifications_repo_interface.dart';

@injectable
class MarkAllReadUseCase {
  const MarkAllReadUseCase(this._repo);

  final NotificationsRepo _repo;

  Future<ResultApi<void>> call() => _repo.markAllRead();
}
