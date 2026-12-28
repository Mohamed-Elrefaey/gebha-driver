import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';

import 'package:gebha_driver/features/auth/domain/use_case/reset_password_use_case.dart';

/// The state is null until a new password is first submitted.
@injectable
class ResetPasswordCubit extends Cubit<BaseState<void>?> {
  ResetPasswordCubit(this._resetPassword) : super(null);

  final ResetPasswordUseCase _resetPassword;

  Future<void> submit(String password) async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await _resetPassword(password);
    if (isClosed) return;

    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
