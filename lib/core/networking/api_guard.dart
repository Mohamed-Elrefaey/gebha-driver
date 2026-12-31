import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:http/http.dart' show ClientException;

/// How long to wait for an operation that needs the server. Offline, Firestore
/// keeps a write waiting forever instead of failing.
const Duration serverTimeout = Duration(seconds: 15);

/// Runs [action] and turns whatever it throws into an [AppError].
///
/// Pass `timeout: serverTimeout` for Firestore writes. A write that timed out
/// can still reach the server later, so it must be safe to repeat.
Future<ResultApi<T>> guardApi<T>(
  String operation,
  Future<T> Function() action, {
  String? fallback,
  String? Function(String code)? messageForCode,
  Duration? timeout,
}) async {
  try {
    final result = action();
    return Success(await (timeout == null ? result : result.timeout(timeout)));
  } catch (error, stackTrace) {
    log('$operation failed', error: error, stackTrace: stackTrace);
    return toAppError(
      error,
      fallback: fallback,
      messageForCode: messageForCode,
    );
  }
}

/// The only place that decides an error's type and message.
///
/// [messageForCode] can word a Firebase code for one feature. [fallback]
/// replaces the general message of bad data and server errors.
AppError<T> toAppError<T>(
  Object error, {
  String? fallback,
  String? Function(String code)? messageForCode,
}) {
  final type = _typeOf(error);
  final ownMessage = error is FirebaseException
      ? messageForCode?.call(error.code)
      : null;
  return AppError(ownMessage ?? _messageOf(type, fallback), type: type);
}

AppErrorType _typeOf(Object error) => switch (error) {
  TimeoutException() ||
  FirebaseException(code: 'deadline-exceeded') => AppErrorType.timeout,
  FirebaseException(
    code: 'unavailable' ||
        'network-request-failed' ||
        // Storage gave up on a lost connection.
        'retry-limit-exceeded',
  ) ||
  // The connection failed, or was lost on the way.
  ClientException() => AppErrorType.noInternet,
  FirebaseException(
    code: 'permission-denied' ||
        'unauthorized' ||
        'unauthenticated' ||
        'user-disabled' ||
        'user-not-found' ||
        'user-token-expired' ||
        'invalid-user-token' ||
        'requires-recent-login' ||
        'wrong-password' ||
        'invalid-credential',
  ) =>
    AppErrorType.unauthorized,
  FirebaseException(
    code: 'invalid-argument' ||
        'out-of-range' ||
        'data-loss' ||
        'invalid-phone-number' ||
        'invalid-verification-code',
  ) ||
  FormatException() ||
  TypeError() => AppErrorType.badData,
  _ => AppErrorType.server,
};

String _messageOf(AppErrorType type, String? fallback) => switch (type) {
  AppErrorType.noInternet => texts.errorNoInternet,
  AppErrorType.timeout => texts.errorTimeout,
  AppErrorType.unauthorized => texts.errorUnauthorized,
  AppErrorType.badData => fallback ?? texts.errorBadData,
  AppErrorType.server => fallback ?? texts.errorServer,
};
