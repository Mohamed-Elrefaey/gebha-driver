import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchSessionEndsUseCase {
  const WatchSessionEndsUseCase(this._repo);

  final ShiftRepo _repo;

  Stream<DateTime> call() => _repo.sessionEnds;
}
