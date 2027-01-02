import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';

/// The points of a shift that wait on the phone, one file for each hour.
abstract interface class PlaceStore {
  Future<void> append(String shiftId, String hour, VehiclePoint point);

  /// The oldest first.
  Future<List<String>> hours(String shiftId);

  Future<List<VehiclePoint>> read(String shiftId, String hour);

  Future<void> delete(String shiftId, String hour);

  /// What the server said last, for a start without a network.
  Future<({Duration? difference, Duration? interval})> readServer(
    String shiftId,
  );

  Future<void> saveServer(
    String shiftId, {
    Duration? difference,
    Duration? interval,
  });
}
