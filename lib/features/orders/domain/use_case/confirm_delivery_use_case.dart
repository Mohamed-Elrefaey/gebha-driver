import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/code_check.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class ConfirmDeliveryUseCase {
  const ConfirmDeliveryUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Future<ResultApi<CodeCheck>> call(String orderId, String code) =>
      _ordersRepo.confirmDelivery(orderId, code);
}
