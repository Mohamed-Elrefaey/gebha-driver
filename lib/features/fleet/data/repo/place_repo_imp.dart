import 'dart:developer';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/cairo_time.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_errors.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_store_interface.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PlaceRepo)
class PlaceRepoImpl implements PlaceRepo {
  PlaceRepoImpl(this._session, this._store, this._dataSource);

  /// What the server takes in one hour.
  static const int _maxPoints = 3600;

  final Session _session;
  final PlaceStore _store;
  final PlaceDataSource _dataSource;

  String? get _shiftId => _session.fleet?.shiftId;

  @override
  Future<ResultApi<Duration?>> sync() => guardFleet('syncPlaces', () async {
    final shiftId = _shiftId;
    if (shiftId == null) return null;
    try {
      final difference = await _dataSource.readClockDifference();
      await _store.saveServer(shiftId, difference: difference);
    } catch (error, stackTrace) {
      // Without a network, the difference that was read before still holds.
      if ((await _store.readServer(shiftId)).difference == null) rethrow;
      log('serverTime failed', error: error, stackTrace: stackTrace);
    }
    return (await _store.readServer(shiftId)).interval;
  });

  @override
  Future<ResultApi<VehiclePoint?>> record(DriverPosition position) =>
      guardFleet('recordPlace', () async {
        final shiftId = _shiftId;
        if (shiftId == null) return null;
        final difference = (await _store.readServer(shiftId)).difference;
        if (difference == null) return null;
        final now = DateTime.now().add(difference);
        final point = VehiclePoint(
          at: now.millisecondsSinceEpoch,
          latitude: position.place.latitude,
          longitude: position.place.longitude,
          speed: position.speedKmh,
          heading: position.heading,
        );
        await _store.append(shiftId, cairoHour(now), point);
        return point;
      });

  @override
  Future<ResultApi<Duration?>> report(VehiclePoint point) =>
      guardFleet('reportPlace', () async {
        final shiftId = _shiftId;
        if (shiftId == null) return null;
        final interval = await _dataSource.report(point);
        await _store.saveServer(shiftId, interval: interval);
        return interval;
      });

  @override
  Future<ResultApi<void>> sendTrack({
    required bool isRecording,
    required bool withCurrent,
  }) => guardFleet('saveTrackHour', () async {
    final shiftId = _shiftId;
    if (shiftId == null) return;
    final difference = (await _store.readServer(shiftId)).difference;
    if (difference == null) return;
    final current = cairoHour(DateTime.now().add(difference));
    Object? failure;
    for (final hour in await _store.hours(shiftId)) {
      final isCurrent = hour == current;
      if (isCurrent && isRecording && !withCurrent) continue;
      final points = await _store.read(shiftId, hour);
      try {
        if (points.isNotEmpty) {
          await _dataSource.saveHour(
            hour,
            points.length > _maxPoints
                ? points.sublist(points.length - _maxPoints)
                : points,
          );
        }
        // Points still join the hour that is going on, and a later copy of it
        // has all of them.
        if (!(isCurrent && isRecording)) await _store.delete(shiftId, hour);
      } catch (error) {
        // One that the server refuses must not hold the others back.
        failure = error;
      }
    }
    if (failure != null) throw failure;
  });
}
