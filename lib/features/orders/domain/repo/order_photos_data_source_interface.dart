import 'dart:typed_data';

abstract interface class OrderPhotosDataSource {
  /// The JPEG at [path] in Storage.
  Future<Uint8List> getPhoto(String path);
}
