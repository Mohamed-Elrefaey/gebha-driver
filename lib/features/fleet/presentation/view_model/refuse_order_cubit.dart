import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/refuse_fleet_order_use_case.dart';
import 'package:injectable/injectable.dart';

/// Gives an order back. The state is null until [refuse] is called.
@injectable
class RefuseOrderCubit extends Cubit<BaseState<void>?> {
  RefuseOrderCubit(this._refuse) : super(null);

  final RefuseFleetOrderUseCase _refuse;

  /// The same while the values stay, so that a retry is done once.
  (String, String, String)? _request;

  Future<void> refuse(String orderId, String reason) async {
    if (state is LoadingState) return;
    final requestId = switch (_request) {
      (final order, final why, final id)
          when order == orderId && why == reason =>
        id,
      _ => newRequestId(),
    };
    _request = (orderId, reason, requestId);
    emit(const LoadingState());
    final result = await _refuse(orderId, reason, requestId: requestId);
    if (isClosed) return;
    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
