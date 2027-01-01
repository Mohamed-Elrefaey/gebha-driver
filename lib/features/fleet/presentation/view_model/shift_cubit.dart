import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_session_ends_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_use_case.dart';
import 'package:injectable/injectable.dart';

/// Follows the driver's shift, and ends the session as soon as the server says
/// that it is over. Being offline says nothing about it. The state is null until
/// [load] is called.
@injectable
class ShiftCubit extends Cubit<BaseState<Shift>?> {
  ShiftCubit(this._watchShift, this._watchSessionEnds, this._session)
    : super(null);

  final WatchShiftUseCase _watchShift;
  final WatchSessionEndsUseCase _watchSessionEnds;
  final Session _session;

  StreamSubscription<void>? _shift;
  StreamSubscription<void>? _ends;

  /// Starts listening, or starts again on a retry.
  void load() {
    unawaited(_shift?.cancel());
    emit(const LoadingState());
    final openedAt = DateTime.now();
    _ends ??= _watchSessionEnds().listen((calledAt) {
      // A slow answer about the session before this one.
      if (!calledAt.isBefore(openedAt)) _end(texts.fleetSessionEnded);
    });
    _shift = _watchShift().listen(_onResult);
  }

  void _onResult(ResultApi<Shift> result) {
    switch (result) {
      case Success(data: Shift(status: ShiftStatus.closed)):
        _end(texts.shiftClosed);
      case Success(data: Shift(status: ShiftStatus.cancelled)):
        _end(texts.shiftCancelled);
      case Success(data: Shift(isMySession: false)):
      // The rules refuse every session but the current one.
      case AppError(type: AppErrorType.unauthorized):
        _end(texts.fleetSessionEnded);
      case Success(:final data):
        emit(SuccessState(data));
      case AppError(:final messageError):
        // The last known shift says more than an error.
        if (state is! SuccessState) emit(ErrorState(messageError));
    }
  }

  /// `Session.ended` opens login.
  void _end(String message) => unawaited(_session.end(message));

  @override
  Future<void> close() {
    unawaited(_shift?.cancel());
    unawaited(_ends?.cancel());
    return super.close();
  }
}
