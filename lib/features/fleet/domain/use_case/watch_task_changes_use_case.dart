import 'package:gebha_driver/features/fleet/domain/repo/shift_task_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchTaskChangesUseCase {
  const WatchTaskChangesUseCase(this._repo);

  final ShiftTaskRepo _repo;

  Stream<void> call() => _repo.changes;
}
