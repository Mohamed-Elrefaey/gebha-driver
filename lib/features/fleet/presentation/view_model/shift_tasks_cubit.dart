import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/confirm_task_reading_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/get_shift_tasks_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/remove_shift_task_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/send_shift_tasks_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_task_changes_use_case.dart';
import 'package:injectable/injectable.dart';

/// Sends the tasks that wait on the phone, and tries again until the server
/// answers. The state is null until [send] is called.
@injectable
class ShiftTasksCubit extends Cubit<BaseState<TaskQueue>?> {
  ShiftTasksCubit(
    this._getTasks,
    this._send,
    this._remove,
    this._confirmReading,
    this._watchChanges,
  ) : super(null);

  static const Duration retryEvery = Duration(seconds: 30);

  final GetShiftTasksUseCase _getTasks;
  final SendShiftTasksUseCase _send;
  final RemoveShiftTaskUseCase _remove;
  final ConfirmTaskReadingUseCase _confirmReading;
  final WatchTaskChangesUseCase _watchChanges;

  StreamSubscription<void>? _changes;
  Timer? _retry;
  bool _isSending = false;

  /// The queue as it was shown last.
  TaskQueue _queue = const TaskQueue();

  Future<void> send() async {
    _changes ??= _watchChanges().listen((_) => _onChange());
    if (_isSending) return;
    _isSending = true;
    _retry?.cancel();
    await _show(problem: _queue.problem);
    final sent = await _send();
    if (isClosed) return;
    _isSending = false;
    switch (sent) {
      case Success():
        await _show();
      case AppError(:final messageError):
        await _show(problem: messageError);
        if (!isClosed) _retry = Timer(retryEvery, send);
    }
  }

  Future<void> remove(String requestId) => _remove(requestId);

  Future<void> confirmReading(String requestId) async {
    await _confirmReading(requestId);
    if (!isClosed) await send();
  }

  Future<void> _onChange() async {
    if (_isSending) return _show(problem: _queue.problem);
    await _show(problem: _queue.problem);
    // One was added on another screen, or by this one just now.
    if (_queue.problem == null &&
        _queue.tasks.any((task) => task.refusal == null)) {
      await send();
    }
  }

  Future<void> _show({String? problem}) async {
    final result = await _getTasks();
    if (isClosed) return;
    final tasks = switch (result) {
      Success(:final data) => data,
      AppError() => _queue.tasks,
    };
    _queue = TaskQueue(
      tasks: tasks,
      problem: tasks.isEmpty ? null : problem,
      isSending: _isSending,
    );
    emit(SuccessState(_queue));
  }

  @override
  Future<void> close() {
    _retry?.cancel();
    unawaited(_changes?.cancel());
    return super.close();
  }
}
