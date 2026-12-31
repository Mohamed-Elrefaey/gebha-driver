import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/photos/cloudinary_photos.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/features/orders/data/repo/order_photos_data_source_imp.dart';
import 'package:gebha_driver/features/orders/domain/repo/order_photos_data_source_interface.dart';
import 'package:http/http.dart' as http;

/// Chooses between Cloudinary, for the trial, and Firebase Storage. Nothing else
/// knows where the photos are.
class TrialPhotos implements PhotoUploader, OrderPhotosDataSource {
  const TrialPhotos(this._trial, this._client, this._storage);

  final TrialConfig _trial;
  final http.Client _client;

  /// Asked for only when it is used.
  final FirebaseStorage Function() _storage;

  Future<CloudinaryPhotos?> _cloudinary() async =>
      switch ((await _trial.settings()).cloudinary) {
        (:final cloud, :final preset) => CloudinaryPhotos(
          _client,
          cloud: cloud,
          preset: preset,
        ),
        null => null,
      };

  Future<PhotoUploader> _chosen() async =>
      await _cloudinary() ?? FirebasePhotoUploader(_storage());

  @override
  Future<void> upload({
    required String filePath,
    required String storagePath,
    void Function(double progress)? onProgress,
  }) async => (await _chosen()).upload(
    filePath: filePath,
    storagePath: storagePath,
    onProgress: onProgress,
  );

  @override
  Future<void> delete(String storagePath) async =>
      (await _chosen()).delete(storagePath);

  @override
  Future<Uint8List> getPhoto(String path) async =>
      switch (await _cloudinary()) {
        final photos? => photos.download(path),
        null => FirebaseOrderPhotosDataSource(_storage()).getPhoto(path),
      };
}
