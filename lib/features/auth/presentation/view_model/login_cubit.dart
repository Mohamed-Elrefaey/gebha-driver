import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/use_case/start_login_use_case.dart';

/// The state is null until the phone number is first submitted.
@injectable
class LoginCubit extends Cubit<BaseState<LoginStep>?> {
  LoginCubit(this._startLogin) : super(null);

  final StartLoginUseCase _startLogin;

  Future<void> submitPhone(String phone) async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await _startLogin(phone);
    if (isClosed) return;

    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
