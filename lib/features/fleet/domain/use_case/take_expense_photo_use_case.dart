import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class TakeExpensePhotoUseCase {
  const TakeExpensePhotoUseCase(this._repo);

  final ShiftTaskRepo _repo;

  Future<ResultApi<TaskPhoto?>> call(ExpensePhotoKind kind) =>
      _repo.takePhoto(kind);
}
