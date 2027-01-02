import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class AddShiftWorkUseCase {
  const AddShiftWorkUseCase(this._repo);

  final ShiftWorkRepo _repo;

  Future<ResultApi<ShiftWork>> call({
    required ShiftStage stage,
    required int odometerKm,
    required FuelLevel fuel,
    required List<ShiftPhoto> photos,
    bool confirmedJump = false,
  }) => _repo.add(
    stage: stage,
    odometerKm: odometerKm,
    fuel: fuel,
    photos: photos,
    confirmedJump: confirmedJump,
  );
}
