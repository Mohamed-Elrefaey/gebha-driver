import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchShiftWorkUseCase {
  const WatchShiftWorkUseCase(this._repo);

  final ShiftWorkRepo _repo;

  Stream<ShiftWork?> call() => _repo.changes;
}
