import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class TakePhotoUseCase {
  const TakePhotoUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Future<ResultApi<String?>> call() => _ordersRepo.takePhoto();
}
