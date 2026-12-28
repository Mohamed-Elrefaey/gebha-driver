import 'dart:developer';

import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/repo/device_location_interface.dart';
import 'package:gebha_driver/features/tracking/domain/repo/tracking_data_source_interface.dart';
import 'package:gebha_driver/features/tracking/domain/repo/tracking_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TrackingRepo)
class TrackingRepoImpl implements TrackingRepo {
  const TrackingRepoImpl(this._device, this._dataSource);

  final DeviceLocation _device;
  final TrackingDataSource _dataSource;

  @override
  Future<LocationAccess> access() => _orDenied(_device.access);

  @override
  Future<LocationAccess> requestAccess() => _orDenied(_device.requestAccess);

  /// The driver can then try again from the same card.
  Future<LocationAccess> _orDenied(
    Future<LocationAccess> Function() read,
  ) async {
    try {
      return await read();
    } catch (error, stackTrace) {
      log('locationAccess failed', error: error, stackTrace: stackTrace);
      return LocationAccess.denied;
    }
  }

  @override
  Future<ResultApi<DriverPosition>> currentPosition() =>
      guardApi('currentPosition', _device.current);

  @override
  Stream<ResultApi<DriverPosition>> watchPosition() =>
      _device.watch().toResults('watchPosition');

  @override
  Future<ResultApi<void>> share(
    Set<String> orderIds,
    DriverPosition position,
  ) => guardApi(
    'sharePosition',
    () => Future.wait([
      for (final orderId in orderIds) _dataSource.save(orderId, position),
    ]),
    timeout: serverTimeout,
  );
}
