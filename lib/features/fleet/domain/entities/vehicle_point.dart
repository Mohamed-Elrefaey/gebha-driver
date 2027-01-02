/// Where the vehicle was at one moment, as the server reads it.
class VehiclePoint {
  const VehiclePoint({
    required this.at,
    required this.latitude,
    required this.longitude,
    this.speed,
    this.heading,
  });

  /// Milliseconds by the clock of the server.
  final int at;
  final double latitude;
  final double longitude;

  /// Kilometres an hour.
  final double? speed;

  /// Degrees from the north.
  final double? heading;
}
