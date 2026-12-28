import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';

abstract interface class ApplicationRepo {
  /// The signed-in account's application. A draft when there is none.
  Stream<ResultApi<DriverApplication>> watchApplication();
}
