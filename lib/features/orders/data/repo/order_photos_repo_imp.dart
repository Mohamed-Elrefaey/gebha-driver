import 'dart:typed_data';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/repo/order_photos_data_source_interface.dart';
import 'package:gebha_driver/features/orders/domain/repo/order_photos_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: OrderPhotosRepo)
class OrderPhotosRepoImpl implements OrderPhotosRepo {
  const OrderPhotosRepoImpl(this._dataSource);

  final OrderPhotosDataSource _dataSource;

  @override
  Future<ResultApi<Uint8List>> getPhoto(String path) => guardApi(
    'getOrderPhoto',
    () => _dataSource.getPhoto(path),
    fallback: texts.errorLoadPhoto,
    // Storage keeps trying for minutes on a lost connection.
    timeout: serverTimeout,
  );
}
