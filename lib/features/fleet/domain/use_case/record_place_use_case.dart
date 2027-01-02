import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_repo_interface.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:injectable/injectable.dart';

@injectable
class RecordPlaceUseCase {
  const RecordPlaceUseCase(this._repo);

  final PlaceRepo _repo;

  Future<ResultApi<VehiclePoint?>> call(DriverPosition position) =>
      _repo.record(position);
}
