import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart';

@injectable
class RequestPushPermissionUseCase {
  const RequestPushPermissionUseCase(this._repo);

  final PushRepo _repo;

  Future<ResultApi<bool>> call() => _repo.requestPermission();
}
