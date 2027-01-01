import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetWaitingShiftWorkUseCase {
  const GetWaitingShiftWorkUseCase(this._repo);

  final ShiftWorkRepo _repo;

  Future<ResultApi<ShiftWork?>> call() => _repo.getWaiting();
}
