import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_errors.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftRepo)
class ShiftRepoImpl implements ShiftRepo {
  const ShiftRepoImpl(this._dataSource);

  final ShiftDataSource _dataSource;

  @override
  Stream<ResultApi<Shift>> watchShift() =>
      _dataSource.watchShift().toResults('watchShift');

  @override
  Stream<ResultApi<FleetDriver>> watchDriver() =>
      _dataSource.watchDriver().toResults('watchFleetDriver');

  @override
  Stream<DateTime> get sessionEnds => _dataSource.sessionEnds;

  @override
  Future<ResultApi<void>> startReturn() =>
      guardFleet('startReturn', _dataSource.startReturn);

  @override
  Future<ResultApi<void>> cancelReturn() =>
      guardFleet('cancelReturn', _dataSource.cancelReturn);
}
