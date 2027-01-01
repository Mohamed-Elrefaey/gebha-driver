import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class CancelReturnUseCase {
  const CancelReturnUseCase(this._repo, this._work);

  final ShiftRepo _repo;
  final ShiftWorkRepo _work;

  /// Not while the return is on its way to the server, which may have it already.
  Future<ResultApi<void>> call() async {
    if (await _work.getWaiting() case Success(
      data: ShiftWork(stage: ShiftStage.handIn, refusal: null),
    )) {
      return AppError(texts.errorShiftWorkWaiting, type: AppErrorType.badData);
    }
    return _repo.cancelReturn();
  }
}
