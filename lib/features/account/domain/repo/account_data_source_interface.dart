import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';

abstract interface class AccountDataSource {
  /// Null when nobody is signed in.
  Stream<DriverProfile?> watchProfile();

  Future<void> setNewOrders({required bool isOn});

  /// The path of a photo on the device, or null when the driver went back.
  Future<String?> takePhoto({required bool fromGallery});

  /// Uploads the photo at [filePath] in place of the old one.
  Future<void> setPhoto(String filePath);

  Future<void> removePhoto();
}
