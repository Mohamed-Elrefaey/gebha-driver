import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class ReadServerClockUseCase {
  const ReadServerClockUseCase(this._repo);

  final ErrandsRepo _repo;

  Future<ResultApi<ServerClock>> call() => _repo.readClock();
}
