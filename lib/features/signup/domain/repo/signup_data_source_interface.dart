import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

abstract interface class SignupDataSource {
  /// Throws when nobody is signed in.
  String get userId;

  /// An empty draft when nothing was saved yet.
  Stream<DriverApplication> watchApplication();
  Future<void> saveStep(SignupStep step);
  Future<void> saveName(String name);

  /// Also drops the documents and the plate number of the vehicle before.
  Future<void> saveVehicle(DriverVehicle vehicle);
  Future<void> savePlateNumber(String plateNumber);
  Future<void> saveDocument(DriverDocument document, String path);
  Future<void> submit();
}
