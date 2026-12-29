import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:gebha_driver/core/photos/cloudinary_photos.dart';
import 'package:gebha_driver/features/orders/domain/repo/order_photos_data_source_interface.dart';

class FirebaseOrderPhotosDataSource implements OrderPhotosDataSource {
  const FirebaseOrderPhotosDataSource(this._storage);

  /// The largest photo the rules accept.
  static const int _maxBytes = 5 * 1024 * 1024;

  final FirebaseStorage _storage;

  @override
  Future<Uint8List> getPhoto(String path) async {
    final bytes = await _storage.ref(path).getData(_maxBytes);
    if (bytes == null) throw const FormatException('An empty photo');
    return bytes;
  }
}

class CloudinaryOrderPhotosDataSource implements OrderPhotosDataSource {
  const CloudinaryOrderPhotosDataSource(this._photos);

  final CloudinaryPhotos _photos;

  @override
  Future<Uint8List> getPhoto(String path) => _photos.download(path);
}
