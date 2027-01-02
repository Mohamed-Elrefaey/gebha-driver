import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_sending.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/get_waiting_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/send_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_work_use_case.dart';
import 'package:injectable/injectable.dart';

/// Sends the work that waits on the phone as soon as it is there, and tries again
/// until the server answers. The state is null until [send] is called.
@injectable
class ShiftWorkCubit extends Cubit<BaseState<ShiftSending>?> {
  ShiftWorkCubit(this._getWaiting, this._send, this._watchWork) : super(null);

  static const Duration retryEvery = Duration(seconds: 30);

  final GetWaitingShiftWorkUseCase _getWaiting;
  final SendShiftWorkUseCase _send;
  final WatchShiftWorkUseCase _watchWork;

  StreamSubscription<void>? _changes;
  Timer? _retry;
  bool _isSending = false;

  /// Call it when the screen opens, and when the driver does not want to wait for
  /// the next try.
  Future<void> send() async {
    if (_isSending) return;
    _isSending = true;
    _retry?.cancel();
    _changes ??= _watchWork().listen(_onChange);
    final waiting = await _getWaiting();
    if (isClosed) return;
    final work = switch (waiting) {
      Success(:final data) => data,
      AppError() => null,
    };
    _show(work, problem: _problem);
    // Also when the phone could not read it: it may still be there.
    final sent = waiting is Success && work == null
        ? const Success<ShiftWork?>(null)
        : await _send();
    if (isClosed) return;
    _isSending = false;
    switch (sent) {
      case Success(:final data):
        _show(data);
      case AppError(:final messageError):
        _show(_work, problem: messageError);
        _retry = Timer(retryEvery, send);
    }
  }

  ShiftWork? get _work => _last?.work;

  String? get _problem => _last?.problem;

  ShiftSending? get _last => switch (state) {
    SuccessState(:final data) => data,
    _ => null,
  };

  void _onChange(ShiftWork? work) {
    if (_isSending) {
      _show(work, problem: _problem);
    } else if (work != null && work.refusal == null) {
      // The driver has just confirmed it.
      unawaited(send());
    } else {
      _retry?.cancel();
      _show(work);
    }
  }

  void _show(ShiftWork? work, {String? problem}) => emit(
    SuccessState(
      ShiftSending(work: work, problem: problem, isSending: _isSending),
    ),
  );

  @override
  Future<void> close() {
    _retry?.cancel();
    unawaited(_changes?.cancel());
    return super.close();
  }
}
