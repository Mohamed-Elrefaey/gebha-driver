import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_items_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_use_case.dart';
import 'package:injectable/injectable.dart';

/// One order of the driver. The state is null until [load] is called.
@injectable
class OrderCubit extends Cubit<BaseState<OrderView>?> {
  OrderCubit(this._watchOrder, this._watchItems) : super(null);

  final WatchOrderUseCase _watchOrder;
  final WatchOrderItemsUseCase _watchItems;

  final List<StreamSubscription<void>> _subscriptions = [];

  // Null until the stream sends its first value.
  ResultApi<DriverOrder>? _order;
  ResultApi<List<OrderItem>>? _items;

  /// Starts listening, or starts again on a retry.
  void load(String orderId) {
    _cancel();
    _order = null;
    _items = null;
    emit(const LoadingState());
    _subscriptions.addAll([
      _watchOrder(orderId).listen((result) {
        _order = result;
        _show();
      }),
      _watchItems(orderId).listen((result) {
        _items = result;
        _show();
      }),
    ]);
  }

  void _show() {
    final BaseState<OrderView>? next = switch ((_order, _items)) {
      (AppError(:final messageError), _) ||
      (_, AppError(:final messageError)) => ErrorState(messageError),
      (Success(data: final order), Success(data: final items)) => SuccessState(
        OrderView(order: order, items: items),
      ),
      _ => null,
    };
    if (next != null) emit(next);
  }

  void _cancel() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  @override
  Future<void> close() {
    _cancel();
    return super.close();
  }
}
