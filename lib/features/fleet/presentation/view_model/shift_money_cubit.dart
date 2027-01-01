import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/get_shift_money_use_case.dart';
import 'package:injectable/injectable.dart';

/// The sums of the shift, as the server adds them up. The state is null until
/// [load] is called.
@injectable
class ShiftMoneyCubit extends Cubit<BaseState<ShiftMoney>?> {
  ShiftMoneyCubit(this._getMoney) : super(null);

  final GetShiftMoneyUseCase _getMoney;

  /// Grows with every call, so that a slow answer does not cover a newer one.
  int _run = 0;

  /// Also to add them up again. What is shown stays until the answer comes.
  Future<void> load() async {
    final run = ++_run;
    if (state is! SuccessState) emit(const LoadingState());
    final result = await _getMoney();
    if (isClosed || run != _run) return;
    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
