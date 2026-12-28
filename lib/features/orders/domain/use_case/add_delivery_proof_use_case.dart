import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class AddDeliveryProofUseCase {
  const AddDeliveryProofUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Future<ResultApi<void>> call(String orderId, String photo) =>
      _ordersRepo.addDeliveryProof(orderId, photo);
}
