import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchErrandUseCase {
  const WatchErrandUseCase(this._repo);

  final ErrandsRepo _repo;

  Stream<ResultApi<Errand?>> call(String errandId) =>
      _repo.watchErrand(errandId);
}
