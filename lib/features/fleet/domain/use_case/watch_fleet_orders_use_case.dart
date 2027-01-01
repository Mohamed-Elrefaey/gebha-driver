import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_repo_interface.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchFleetOrdersUseCase {
  const WatchFleetOrdersUseCase(this._repo);

  final FleetWorkdayRepo _repo;

  Stream<ResultApi<List<DriverOrder>>> call() => _repo.watchOrders();
}
