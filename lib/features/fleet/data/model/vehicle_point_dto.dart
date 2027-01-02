import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';

class VehiclePointDto {
  /// The server takes no faster speed, and one such value would lose the hour.
  static const double _maxSpeed = 300;

  static Map<String, Object?> toMap(VehiclePoint point) => {
    'at': point.at,
    'latitude': point.latitude,
    'longitude': point.longitude,
    'speed': ?point.speed?.clamp(0, _maxSpeed),
    'heading': ?point.heading,
  };

  static VehiclePoint fromMap(Map<String, dynamic> map) => VehiclePoint(
    at: map['at'] as int,
    latitude: (map['latitude'] as num).toDouble(),
    longitude: (map['longitude'] as num).toDouble(),
    speed: (map['speed'] as num?)?.toDouble(),
    heading: (map['heading'] as num?)?.toDouble(),
  );
}
