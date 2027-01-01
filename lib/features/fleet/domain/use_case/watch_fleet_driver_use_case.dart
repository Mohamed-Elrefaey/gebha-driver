import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchFleetDriverUseCase {
  const WatchFleetDriverUseCase(this._repo);

  final ShiftRepo _repo;

  Stream<ResultApi<FleetDriver>> call() => _repo.watchDriver();
}
