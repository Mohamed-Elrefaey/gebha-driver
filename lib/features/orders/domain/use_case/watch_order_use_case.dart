import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchOrderUseCase {
  const WatchOrderUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Stream<ResultApi<DriverOrder>> call(String orderId) =>
      _ordersRepo.watchOrder(orderId);
}
