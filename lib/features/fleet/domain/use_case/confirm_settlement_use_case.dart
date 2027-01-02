import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class ConfirmSettlementUseCase {
  const ConfirmSettlementUseCase(this._repo);

  final FleetWorkdayRepo _repo;

  Future<ResultApi<void>> call(ShiftMoney seen) =>
      _repo.confirmSettlement(seen);
}
