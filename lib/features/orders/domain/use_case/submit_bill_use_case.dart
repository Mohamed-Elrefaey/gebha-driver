import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SubmitBillUseCase {
  const SubmitBillUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Future<ResultApi<BillStatus>> call(
    String orderId,
    int itemsTotal,
    String photo, {
    int? shopIndex,
  }) =>
      _ordersRepo.submitBill(orderId, itemsTotal, photo, shopIndex: shopIndex);
}
