import 'dart:typed_data';

import 'package:gebha_driver/core/networking/result_api.dart';

abstract interface class OrderPhotosRepo {
  Future<ResultApi<Uint8List>> getPhoto(String path);
}
