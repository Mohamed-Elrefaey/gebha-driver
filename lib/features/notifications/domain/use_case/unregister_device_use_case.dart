import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart';

/// Sign-out calls this while the user is still signed in.
@injectable
class UnregisterDeviceUseCase {
  const UnregisterDeviceUseCase(this._repo);

  final PushRepo _repo;

  Future<ResultApi<void>> call() => _repo.unregisterDevice();
}
