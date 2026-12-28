import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/use_case/send_reset_code_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/sign_in_with_password_use_case.dart';

/// Succeeds with [SignedIn] when the password is right, and with [CodeSent]
/// after asking to reset it. The state is null until the first action.
@injectable
class PasswordCubit extends Cubit<BaseState<PhoneVerification>?> {
  PasswordCubit(this._signIn, this._sendResetCode) : super(null);

  final SignInWithPasswordUseCase _signIn;
  final SendResetCodeUseCase _sendResetCode;

  Future<void> signIn({
    required String phoneNumber,
    required String password,
  }) => _run(() => _signIn(phoneNumber: phoneNumber, password: password));

  Future<void> forgotPassword(String phoneNumber) =>
      _run(() => _sendResetCode(phoneNumber));

  Future<void> _run(
    Future<ResultApi<PhoneVerification>> Function() action,
  ) async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await action();
    if (isClosed) return;

    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
