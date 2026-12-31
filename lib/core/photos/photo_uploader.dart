import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Only data sources use it. Repos turn what it throws into an `AppError`.
abstract interface class PhotoUploader {
  /// Uploads the JPEG at [filePath] to [storagePath]. A path is written once
  /// and never replaced, so a new photo needs a new path.
  ///
  /// [onProgress] goes from 0 to 1.
  Future<void> upload({
    required String filePath,
    required String storagePath,
    void Function(double progress)? onProgress,
  });

  Future<void> delete(String storagePath);
}

class FirebasePhotoUploader implements PhotoUploader {
  const FirebasePhotoUploader(this._storage);

  final FirebaseStorage _storage;

  @override
  Future<void> upload({
    required String filePath,
    required String storagePath,
    void Function(double progress)? onProgress,
  }) async {
    final task = _storage
        .ref(storagePath)
        .putFile(File(filePath), SettableMetadata(contentType: 'image/jpeg'));
    final progress = task.snapshotEvents.listen(
      (snapshot) {
        if (snapshot.totalBytes > 0) {
          onProgress?.call(snapshot.bytesTransferred / snapshot.totalBytes);
        }
      },
      // The same error also comes from the task itself.
      onError: (_) {},
    );
    try {
      await task;
    } finally {
      await progress.cancel();
    }
  }

  @override
  Future<void> delete(String storagePath) => _storage.ref(storagePath).delete();
}
