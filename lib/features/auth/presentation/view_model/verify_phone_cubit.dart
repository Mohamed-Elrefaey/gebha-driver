import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/use_case/resend_code_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/verify_code_use_case.dart';

/// Succeeds with [SignedIn] when the code is right, and with a new [CodeSent]
/// after a resend. The state is null until the first action.
@injectable
class VerifyPhoneCubit extends Cubit<BaseState<PhoneVerification>?> {
  VerifyPhoneCubit(this._verifyCode, this._resendCode) : super(null);

  final VerifyCodeUseCase _verifyCode;
  final ResendCodeUseCase _resendCode;

  Future<void> verifyCode(CodeSent codeSent, String smsCode) => _run(
    () =>
        _verifyCode(verificationId: codeSent.verificationId, smsCode: smsCode),
  );

  Future<void> resendCode(CodeSent codeSent) =>
      _run(() => _resendCode(codeSent));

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
