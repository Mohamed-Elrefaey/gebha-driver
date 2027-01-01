import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/confirm_settlement_use_case.dart';
import 'package:injectable/injectable.dart';

/// The driver agrees to the numbers on the screen. The state is null until then.
@injectable
class ConfirmSettlementCubit extends Cubit<BaseState<void>?> {
  ConfirmSettlementCubit(this._confirm) : super(null);

  final ConfirmSettlementUseCase _confirm;

  Future<void> confirm(ShiftMoney seen) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await _confirm(seen);
    if (isClosed) return;
    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
