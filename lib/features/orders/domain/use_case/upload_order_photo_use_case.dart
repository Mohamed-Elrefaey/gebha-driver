import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class UploadOrderPhotoUseCase {
  const UploadOrderPhotoUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Future<ResultApi<String>> call(
    String orderId,
    OrderPhotoKind kind,
    String file, {
    void Function(double progress)? onProgress,
  }) => _ordersRepo.uploadPhoto(orderId, kind, file, onProgress: onProgress);
}
