import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchErrandContactUseCase {
  const WatchErrandContactUseCase(this._repo);

  final ErrandsRepo _repo;

  Stream<ResultApi<ErrandContact?>> call(String errandId) =>
      _repo.watchContact(errandId);
}
