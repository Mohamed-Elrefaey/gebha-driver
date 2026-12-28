import 'dart:convert';
import 'dart:typed_data';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/repo/order_photos_repo_interface.dart';
import 'package:gebha_driver/features/orders/domain/use_case/get_order_photo_use_case.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/saved_photo_cubit.dart';

/// One transparent pixel.
final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class FakeOrderPhotosRepo implements OrderPhotosRepo {
  /// Fails the next loads when not null.
  String? error;
  final List<String> loaded = [];

  @override
  Future<ResultApi<Uint8List>> getPhoto(String path) async {
    loaded.add(path);
    return switch (error) {
      final error? => AppError(error),
      null => Success(_pixel),
    };
  }
}

void registerSavedPhotos(OrderPhotosRepo photos) => serviceLocator
    .registerFactory(() => SavedPhotoCubit(GetOrderPhotoUseCase(photos)));
