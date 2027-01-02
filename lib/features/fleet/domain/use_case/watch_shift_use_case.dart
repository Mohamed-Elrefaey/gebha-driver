import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchShiftUseCase {
  const WatchShiftUseCase(this._repo);

  final ShiftRepo _repo;

  Stream<ResultApi<Shift>> call() => _repo.watchShift();
}
