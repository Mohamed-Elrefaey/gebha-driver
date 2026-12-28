import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_order_use_case.dart';
import 'package:injectable/injectable.dart';

/// The state is null until [load] is called. It holds null when the order is
/// not available any more.
@injectable
class AvailableOrderCubit extends Cubit<BaseState<AvailableOrder?>?> {
  AvailableOrderCubit(this._watchOrder) : super(null);

  final WatchAvailableOrderUseCase _watchOrder;

  StreamSubscription<void>? _subscription;

  void load(String orderId) {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchOrder(orderId).listen(
      (result) => emit(switch (result) {
        Success(:final data) => SuccessState(data),
        AppError(:final messageError) => ErrorState(messageError),
      }),
    );
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
