import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/cancel_return_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/start_return_use_case.dart';
import 'package:injectable/injectable.dart';

/// Starts handing the vehicle in, or takes that back. The shift itself tells
/// what came of it. The state is null until the first action, and then has whether
/// the driver is handing it in.
@injectable
class VehicleReturnCubit extends Cubit<BaseState<bool>?> {
  VehicleReturnCubit(this._startReturn, this._cancelReturn) : super(null);

  final StartReturnUseCase _startReturn;
  final CancelReturnUseCase _cancelReturn;

  Future<void> start() => _run(_startReturn.call, isReturning: true);

  Future<void> cancel() => _run(_cancelReturn.call, isReturning: false);

  Future<void> _run(
    Future<ResultApi<void>> Function() action, {
    required bool isReturning,
  }) async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await action();
    if (isClosed) return;

    emit(switch (result) {
      Success() => SuccessState(isReturning),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
