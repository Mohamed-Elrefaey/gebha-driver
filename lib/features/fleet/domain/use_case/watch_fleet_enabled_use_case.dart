import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchFleetEnabledUseCase {
  const WatchFleetEnabledUseCase(this._repo);

  final ShiftCodeRepo _repo;

  Stream<ResultApi<bool>> call() => _repo.watchEnabled();
}
