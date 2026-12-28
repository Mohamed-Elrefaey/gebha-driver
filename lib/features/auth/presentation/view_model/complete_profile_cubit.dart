import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';

import 'package:gebha_driver/features/auth/domain/use_case/complete_profile_use_case.dart';

/// The state is null until the form is first submitted.
@injectable
class CompleteProfileCubit extends Cubit<BaseState<void>?> {
  CompleteProfileCubit(this._completeProfile) : super(null);

  final CompleteProfileUseCase _completeProfile;

  String? get phoneNumber => _completeProfile.phoneNumber;

  Future<void> submit({required String name, required String password}) async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await _completeProfile(name: name, password: password);
    if (isClosed) return;

    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
