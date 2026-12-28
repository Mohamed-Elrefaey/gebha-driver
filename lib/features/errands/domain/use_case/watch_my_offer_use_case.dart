import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchMyOfferUseCase {
  const WatchMyOfferUseCase(this._repo);

  final ErrandsRepo _repo;

  Stream<ResultApi<MyOffer?>> call(String errandId) =>
      _repo.watchMyOffer(errandId);
}
