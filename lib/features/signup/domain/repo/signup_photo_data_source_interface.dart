import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

abstract interface class SignupPhotoDataSource {
  /// The path of the photo on the device, or null when the user went back.
  Future<String?> take(String userId, DriverDocument document);

  /// The photo that was taken when Android closed the app behind the camera.
  Future<(DriverDocument, String)?> takeLost(String userId);

  /// Returns where the photo is in Storage. Every call uses a new path.
  Future<String> upload(
    String userId,
    DriverDocument document,
    String filePath, {
    required void Function(double progress) onProgress,
  });
}
