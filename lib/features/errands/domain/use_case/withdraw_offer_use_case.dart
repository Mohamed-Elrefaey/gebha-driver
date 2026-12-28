import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WithdrawOfferUseCase {
  const WithdrawOfferUseCase(this._repo);

  final ErrandsRepo _repo;

  Future<ResultApi<void>> call(String errandId) =>
      _repo.withdrawOffer(errandId);
}
