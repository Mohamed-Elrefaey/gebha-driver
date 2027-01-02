import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';

abstract interface class PlaceRepo {
  /// Reads the clock of the server, and answers how long to wait between points.
  /// Null until the server has said it once.
  Future<ResultApi<Duration?>> sync();

  /// Keeps the point on the phone. Null when there is no shift, or the clock of
  /// the server was never read.
  Future<ResultApi<VehiclePoint?>> record(DriverPosition position);

  /// For the live map, once. Answers how long to wait before the next one.
  Future<ResultApi<Duration?>> report(VehiclePoint point);

  /// Sends the hours that ended, and the one that is going on when
  /// [withCurrent] is true. While [isRecording], that one stays on the phone.
  Future<ResultApi<void>> sendTrack({
    required bool isRecording,
    required bool withCurrent,
  });
}
