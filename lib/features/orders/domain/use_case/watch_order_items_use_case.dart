import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchOrderItemsUseCase {
  const WatchOrderItemsUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Stream<ResultApi<List<OrderItem>>> call(String orderId) =>
      _ordersRepo.watchItems(orderId);
}
