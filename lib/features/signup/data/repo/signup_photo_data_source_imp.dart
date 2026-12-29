import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_photo_data_source_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: SignupPhotoDataSource)
class DeviceSignupPhotoDataSource implements SignupPhotoDataSource {
  const DeviceSignupPhotoDataSource(this._camera, this._uploader);

  final PhotoCamera _camera;
  final PhotoUploader _uploader;

  /// Holds the document while the camera is open. A lost photo does not say
  /// what it is of, and can belong to another feature or account.
  static String _key(String userId) => 'signup_photo_$userId';

  @override
  Future<String?> take(String userId, DriverDocument document) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key(userId), document.name);
    try {
      return await _camera.take(isSelfie: document == DriverDocument.selfie);
    } finally {
      await preferences.remove(_key(userId));
    }
  }

  @override
  Future<(DriverDocument, String)?> takeLost(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final name = preferences.getString(_key(userId));
    if (name == null) return null;
    await preferences.remove(_key(userId));
    final document = DriverDocument.values.asNameMap()[name];
    final filePath = await _camera.takeLost();
    return document == null || filePath == null ? null : (document, filePath);
  }

  @override
  Future<String> upload(
    String userId,
    DriverDocument document,
    String filePath, {
    required void Function(double progress) onProgress,
  }) async {
    final path = StoragePaths.driverDocument(
      userId,
      document: document.name,
      name: newRequestId(),
    );
    await _uploader.upload(
      filePath: filePath,
      storagePath: path,
      onProgress: onProgress,
    );
    return path;
  }
}
