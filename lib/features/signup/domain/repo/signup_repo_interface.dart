import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

abstract interface class SignupRepo {
  Stream<ResultApi<DriverApplication>> watchApplication();
  Future<ResultApi<void>> saveStep(SignupStep step);
  Future<ResultApi<void>> saveName(String name);
  Future<ResultApi<void>> saveVehicle(DriverVehicle vehicle);
  Future<ResultApi<void>> savePlateNumber(String plateNumber);

  /// The path of the photo on the device, or null when the user went back.
  Future<ResultApi<String?>> takePhoto(DriverDocument document);
  Future<ResultApi<(DriverDocument, String)?>> takeLostPhoto();

  /// Uploads the photo and puts it in the application.
  Future<ResultApi<void>> uploadPhoto(
    DriverDocument document,
    String filePath, {
    required void Function(double progress) onProgress,
  });

  /// Returns what is still missing. The application was sent when it is empty.
  Future<ResultApi<Set<ApplicationItem>>> submit();
}
