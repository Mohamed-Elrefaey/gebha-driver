import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';

/// The phone's own location service.
abstract interface class DeviceLocation {
  Future<LocationAccess> access();
  Future<LocationAccess> requestAccess();
  Future<DriverPosition> current();
  Stream<DriverPosition> watch();
}
