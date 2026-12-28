import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WithdrawItemChangeUseCase {
  const WithdrawItemChangeUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Future<ResultApi<void>> call(String orderId, String changeId) =>
      _ordersRepo.withdrawItemChange(orderId, changeId);
}
