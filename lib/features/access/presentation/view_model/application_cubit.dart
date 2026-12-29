import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/domain/use_case/watch_application_use_case.dart';
import 'package:injectable/injectable.dart';

/// Follows the application of an account that is not a driver's yet. The state
/// is null until [load] is called, and shows `approved` only once the account
/// really has the role.
@injectable
class ApplicationCubit extends Cubit<BaseState<DriverApplication>?> {
  ApplicationCubit(this._watchApplication, this._session) : super(null);

  /// The approval can arrive a moment before the role is in the token.
  static const int _maxTries = 4;
  static const Duration _retryDelay = Duration(seconds: 2);

  final WatchApplicationUseCase _watchApplication;
  final Session _session;

  StreamSubscription<void>? _subscription;

  /// Changes with every new answer, so that slower work on an old one stops.
  int _turn = 0;
  bool _isApproved = false;

  /// Starts listening, or starts again on a retry.
  void load() {
    unawaited(_subscription?.cancel());
    _turn++;
    _isApproved = false;
    emit(const LoadingState());
    _subscription = _watchApplication().listen(_onResult);
  }

  void _onResult(ResultApi<DriverApplication> result) {
    switch (result) {
      case Success(:final data) when data.status == ApplicationStatus.approved:
        // The same document can be sent again.
        if (_isApproved) return;
        _isApproved = true;
        unawaited(_activate(data, ++_turn));
      case Success(:final data):
        _turn++;
        _isApproved = false;
        emit(SuccessState(data));
      case AppError():
        _isApproved = false;
        unawaited(_onError(result, ++_turn));
    }
  }

  Future<void> _activate(DriverApplication application, int turn) async {
    emit(const LoadingState());
    for (var tries = 1; tries <= _maxTries; tries++) {
      final result = await _session.refresh();
      if (_isOld(turn)) return;
      switch (result) {
        case Success(data: AccountAccess.driver):
          return emit(SuccessState(application));
        case Success(data: AccountAccess.signedOut):
          // `Session.ended` opens login.
          return;
        case Success():
          if (tries == _maxTries) break;
          await Future<void>.delayed(_retryDelay);
          if (_isOld(turn)) return;
        case AppError(:final messageError):
          return emit(ErrorState(messageError));
      }
    }
    emit(ErrorState(texts.accountStillActivating));
  }

  Future<void> _onError(AppError<DriverApplication> error, int turn) async {
    // A disabled or signed-out account may not read its application. The
    // session finds out, and then login says why.
    if (error.type == AppErrorType.unauthorized) {
      await _session.refresh();
      if (_isOld(turn) || _session.access == AccountAccess.signedOut) return;
    }
    emit(ErrorState(error.messageError));
  }

  bool _isOld(int turn) => isClosed || turn != _turn;

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
