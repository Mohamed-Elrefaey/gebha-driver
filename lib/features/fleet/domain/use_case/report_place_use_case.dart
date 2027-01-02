import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class ReportPlaceUseCase {
  const ReportPlaceUseCase(this._repo);

  final PlaceRepo _repo;

  Future<ResultApi<Duration?>> call(VehiclePoint point) => _repo.report(point);
}
