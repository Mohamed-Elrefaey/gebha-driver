import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class StartReturnUseCase {
  const StartReturnUseCase(this._repo, this._work);

  final ShiftRepo _repo;
  final ShiftWorkRepo _work;

  /// The photos of a return that was taken back are old, so it starts without them.
  Future<ResultApi<void>> call() async {
    final discarded = await _work.discard(ShiftStage.handIn);
    return discarded is AppError ? discarded : _repo.startReturn();
  }
}
