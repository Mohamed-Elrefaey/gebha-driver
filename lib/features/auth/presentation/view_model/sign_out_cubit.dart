import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';

import 'package:gebha_driver/features/auth/domain/use_case/sign_out_use_case.dart';

/// The state is null until the user signs out.
@injectable
class SignOutCubit extends Cubit<BaseState<void>?> {
  SignOutCubit(this._signOut) : super(null);

  final SignOutUseCase _signOut;

  Future<void> signOut() async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await _signOut();
    if (isClosed) return;

    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
