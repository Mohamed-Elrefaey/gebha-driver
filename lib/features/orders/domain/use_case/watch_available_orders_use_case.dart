import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchAvailableOrdersUseCase {
  const WatchAvailableOrdersUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Stream<ResultApi<List<AvailableOrder>>> call() =>
      _ordersRepo.watchAvailable();
}
