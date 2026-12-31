import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';

abstract interface class AccountRepo {
  Stream<ResultApi<DriverProfile>> watchProfile();

  /// Turns the push of new orders on or off.
  Future<ResultApi<void>> setNewOrders({required bool isOn});

  /// The path of a photo on the device, or null when the driver went back.
  Future<ResultApi<String?>> takePhoto({required bool fromGallery});

  /// Uploads the photo at [filePath] in place of the old one.
  Future<ResultApi<void>> setPhoto(String filePath);

  Future<ResultApi<void>> removePhoto();
}
