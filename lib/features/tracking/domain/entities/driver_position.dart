import 'package:gebha_driver/core/utils/geo_position.dart';

class DriverPosition {
  const DriverPosition({
    required this.place,
    required this.at,
    this.heading,
    this.speedKmh,
  });

  final GeoPosition place;
  final DateTime at;

  /// Where the driver is going, in degrees from the north. Null when they are
  /// not moving.
  final double? heading;

  /// Null when the phone does not know it.
  final double? speedKmh;
}
