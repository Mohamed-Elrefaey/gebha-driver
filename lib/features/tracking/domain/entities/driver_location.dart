import 'package:gebha_driver/core/utils/geo_position.dart';

enum LocationAccess {
  granted,
  denied,

  /// The phone does not ask again, so it is changed in its settings.
  deniedForever,

  /// The location of the whole phone is off.
  turnedOff,
}

class DriverLocation {
  const DriverLocation({required this.access, this.place});

  final LocationAccess access;

  /// Null until it is known.
  final GeoPosition? place;
}
