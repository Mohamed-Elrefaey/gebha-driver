import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/use_case/submit_application_use_case.dart';
import 'package:injectable/injectable.dart';

/// Ends with what the server misses, which is nothing when it was sent. The
/// state is null until [submit] is called.
@injectable
class SubmitApplicationCubit extends Cubit<BaseState<Set<ApplicationItem>>?> {
  SubmitApplicationCubit(this._submitApplication) : super(null);

  final SubmitApplicationUseCase _submitApplication;

  Future<void> submit() async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await _submitApplication();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
