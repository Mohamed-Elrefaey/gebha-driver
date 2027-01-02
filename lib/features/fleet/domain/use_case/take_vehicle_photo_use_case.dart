import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_form_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class TakeVehiclePhotoUseCase {
  const TakeVehiclePhotoUseCase(this._repo);

  final VehicleFormRepo _repo;

  Future<ResultApi<ShiftPhoto?>> call(ShiftStage stage, ShiftPhotoKind kind) =>
      _repo.takePhoto(stage, kind);
}
