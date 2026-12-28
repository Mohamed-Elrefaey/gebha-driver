import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';

abstract interface class TrackingRepo {
  /// Never asks the driver.
  Future<LocationAccess> access();

  /// Asks the driver, or opens the settings where the phone cannot ask.
  Future<LocationAccess> requestAccess();
  Future<ResultApi<DriverPosition>> currentPosition();
  Stream<ResultApi<DriverPosition>> watchPosition();

  /// Shows [position] to the customers of these orders.
  Future<ResultApi<void>> share(Set<String> orderIds, DriverPosition position);
}
