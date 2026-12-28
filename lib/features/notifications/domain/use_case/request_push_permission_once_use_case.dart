import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class RequestPushPermissionOnceUseCase {
  const RequestPushPermissionOnceUseCase(this._repo);

  final PushRepo _repo;

  Future<ResultApi<bool>> call() => _repo.requestPermissionOnce();
}
