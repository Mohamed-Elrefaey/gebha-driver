import 'dart:typed_data';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/repo/order_photos_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetOrderPhotoUseCase {
  const GetOrderPhotoUseCase(this._repo);

  final OrderPhotosRepo _repo;

  Future<ResultApi<Uint8List>> call(String path) => _repo.getPhoto(path);
}
