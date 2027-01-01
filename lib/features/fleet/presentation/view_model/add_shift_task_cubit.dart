import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/add_shift_task_use_case.dart';
import 'package:injectable/injectable.dart';

/// Puts a task in the queue, which gets it to the server. The state is null
/// until [add] is called.
@injectable
class AddShiftTaskCubit extends Cubit<BaseState<void>?> {
  AddShiftTaskCubit(this._add) : super(null);

  final AddShiftTaskUseCase _add;

  Future<void> add(ShiftTask task) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await _add(task);
    if (isClosed) return;
    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
