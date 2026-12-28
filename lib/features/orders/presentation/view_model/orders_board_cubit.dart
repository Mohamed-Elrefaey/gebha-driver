import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/orders_board.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_orders_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_my_orders_use_case.dart';
import 'package:injectable/injectable.dart';

/// The state is null until [load] is called.
@injectable
class OrdersBoardCubit extends Cubit<BaseState<OrdersBoard>?> {
  OrdersBoardCubit(this._watchAvailable, this._watchMine) : super(null);

  final WatchAvailableOrdersUseCase _watchAvailable;
  final WatchMyOrdersUseCase _watchMine;

  final List<StreamSubscription<void>> _subscriptions = [];
  Completer<void>? _refreshing;

  // Null until the stream sends its first value.
  ResultApi<List<AvailableOrder>>? _available;
  ResultApi<List<DriverOrder>>? _mine;

  /// Starts listening, or starts again on a retry.
  void load() {
    emit(const LoadingState());
    _listen();
  }

  /// Listens again and keeps the list on the screen meanwhile. Ends when the
  /// new list is here.
  Future<void> refresh() {
    final refreshing = Completer<void>();
    _finishRefresh();
    _refreshing = refreshing;
    _listen();
    return refreshing.future;
  }

  void _listen() {
    _cancel();
    _available = null;
    _mine = null;
    _subscriptions.addAll([
      _watchAvailable().listen((result) {
        _available = result;
        _show();
      }),
      _watchMine().listen((result) {
        _mine = result;
        _show();
      }),
    ]);
  }

  void _show() {
    final BaseState<OrdersBoard>? next = switch ((_available, _mine)) {
      (AppError(:final messageError), _) ||
      (_, AppError(:final messageError)) => ErrorState(messageError),
      (Success(data: final available), Success(data: final mine)) =>
        SuccessState(OrdersBoard(mine: mine, available: available)),
      _ => null,
    };
    if (next == null) return;
    emit(next);
    _finishRefresh();
  }

  void _finishRefresh() {
    _refreshing?.complete();
    _refreshing = null;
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
    _finishRefresh();
    return super.close();
  }
}
