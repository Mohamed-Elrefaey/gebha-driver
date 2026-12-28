import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/use_case/accept_order_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/advance_order_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/confirm_delivery_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/propose_item_change_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/submit_bill_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/withdraw_item_change_use_case.dart';
import 'package:injectable/injectable.dart';

/// What the driver has just done.
enum OrderAction {
  accepted,
  advanced,
  billSent,
  billOverBudget,
  changeProposed,
  changeWithdrawn,
  delivered,
}

/// Runs one action on an order at a time. The state is null until the first,
/// and ends with what was done.
@injectable
class OrderActionCubit extends Cubit<BaseState<OrderAction>?> {
  OrderActionCubit(
    this._acceptOrder,
    this._advanceOrder,
    this._submitBill,
    this._proposeItemChange,
    this._withdrawItemChange,
    this._confirmDelivery,
  ) : super(null);

  final AcceptOrderUseCase _acceptOrder;
  final AdvanceOrderUseCase _advanceOrder;
  final SubmitBillUseCase _submitBill;
  final ProposeItemChangeUseCase _proposeItemChange;
  final WithdrawItemChangeUseCase _withdrawItemChange;
  final ConfirmDeliveryUseCase _confirmDelivery;

  Future<void> accept(String orderId) =>
      _run(() => _acceptOrder(orderId), (_) => OrderAction.accepted);

  Future<void> advance(String orderId, OrderStatus status) =>
      _run(() => _advanceOrder(orderId, status), (_) => OrderAction.advanced);

  Future<void> submitBill(String orderId, int itemsTotal) => _run(
    () => _submitBill(orderId, itemsTotal),
    (status) => status == BillStatus.overBudget
        ? OrderAction.billOverBudget
        : OrderAction.billSent,
  );

  Future<void> proposeItemChange(ItemProposal proposal) => _run(
    () => _proposeItemChange(proposal),
    (_) => OrderAction.changeProposed,
  );

  Future<void> withdrawItemChange(String orderId, String changeId) => _run(
    () => _withdrawItemChange(orderId, changeId),
    (_) => OrderAction.changeWithdrawn,
  );

  Future<void> confirmDelivery(String orderId, String code) =>
      _run(() => _confirmDelivery(orderId, code), (_) => OrderAction.delivered);

  Future<void> _run<T>(
    Future<ResultApi<T>> Function() action,
    OrderAction Function(T answer) done,
  ) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final data) => SuccessState(done(data)),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
