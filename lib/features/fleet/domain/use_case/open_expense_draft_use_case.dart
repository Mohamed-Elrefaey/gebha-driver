import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class OpenExpenseDraftUseCase {
  const OpenExpenseDraftUseCase(this._repo);

  final ShiftTaskRepo _repo;

  Future<ResultApi<ExpenseDraft>> call() => _repo.openDraft();
}
