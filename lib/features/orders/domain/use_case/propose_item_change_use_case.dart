import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProposeItemChangeUseCase {
  const ProposeItemChangeUseCase(this._ordersRepo);

  final OrdersRepo _ordersRepo;

  Future<ResultApi<void>> call(ItemProposal proposal) =>
      _ordersRepo.proposeItemChange(proposal);
}
