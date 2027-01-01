import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/sign_in_with_shift_code_use_case.dart';
import 'package:injectable/injectable.dart';

/// The state is null until a code is submitted.
@injectable
class ShiftCodeCubit extends Cubit<BaseState<void>?> {
  ShiftCodeCubit(this._signIn) : super(null);

  final SignInWithShiftCodeUseCase _signIn;

  Future<void> submit(String code) async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await _signIn(code);
    if (isClosed) return;

    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
