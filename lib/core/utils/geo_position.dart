import 'dart:math';

/// A point on the map, in degrees.
class GeoPosition {
  const GeoPosition(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// In a straight line.
  double metersTo(GeoPosition other) {
    const earthRadius = 6371000.0;
    double radians(double degrees) => degrees * pi / 180;
    double haversine(double angle) => pow(sin(angle / 2), 2).toDouble();
    final a =
        haversine(radians(other.latitude - latitude)) +
        cos(radians(latitude)) *
            cos(radians(other.latitude)) *
            haversine(radians(other.longitude - longitude));
    return 2 * earthRadius * asin(min(1, sqrt(a)));
  }

  @override
  bool operator ==(Object other) =>
      other is GeoPosition &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
