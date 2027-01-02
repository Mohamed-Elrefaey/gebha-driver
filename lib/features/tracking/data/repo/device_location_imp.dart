import 'package:flutter/foundation.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/repo/device_location_interface.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: DeviceLocation)
class GeolocatorDeviceLocation implements DeviceLocation {
  const GeolocatorDeviceLocation();

  /// Slower than this, in metres a second, the phone only guesses the heading.
  static const double _movingSpeed = 1;

  @override
  Future<LocationAccess> access() async =>
      await Geolocator.isLocationServiceEnabled()
      ? _accessOf(await Geolocator.checkPermission())
      : LocationAccess.turnedOff;

  @override
  Future<LocationAccess> requestAccess() async {
    switch (await access()) {
      case LocationAccess.granted:
        break;
      case LocationAccess.denied:
        return _accessOf(await Geolocator.requestPermission());
      case LocationAccess.deniedForever:
        await Geolocator.openAppSettings();
      case LocationAccess.turnedOff:
        await Geolocator.openLocationSettings();
    }
    return access();
  }

  static LocationAccess _accessOf(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.always ||
        LocationPermission.whileInUse => LocationAccess.granted,
        LocationPermission.deniedForever => LocationAccess.deniedForever,
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationAccess.denied,
      };

  @override
  Future<DriverPosition> current() async => _read(
    await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    ),
  );

  @override
  Stream<DriverPosition> watch() => Geolocator.getPositionStream(
    locationSettings: defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(intervalDuration: const Duration(seconds: 5))
        : const LocationSettings(),
  ).map(_read);

  static DriverPosition _read(Position position) {
    final heading = position.heading;
    final isMoving =
        position.speed >= _movingSpeed && heading >= 0 && heading <= 360;
    return DriverPosition(
      place: GeoPosition(position.latitude, position.longitude),
      at: position.timestamp,
      heading: isMoving ? heading : null,
      speedKmh: position.speed >= 0 ? position.speed * 3.6 : null,
    );
  }
}
