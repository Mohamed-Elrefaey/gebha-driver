import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';

abstract interface class PlaceDataSource {
  /// The clock of the server less the clock of the phone.
  Future<Duration> readClockDifference();

  /// For the live map. Answers how long to wait before the next one.
  Future<Duration> report(VehiclePoint point);

  /// All the points of one hour, such as `2026-12-31T09`.
  Future<void> saveHour(String hour, List<VehiclePoint> points);
}
