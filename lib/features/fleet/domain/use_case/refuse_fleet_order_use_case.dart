import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class RefuseFleetOrderUseCase {
  const RefuseFleetOrderUseCase(this._repo);

  final FleetWorkdayRepo _repo;

  Future<ResultApi<void>> call(
    String orderId,
    String reason, {
    required String requestId,
  }) => _repo.refuseOrder(orderId, reason, requestId: requestId);
}
