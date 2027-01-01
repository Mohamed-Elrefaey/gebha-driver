import 'dart:async';
import 'dart:developer';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:injectable/injectable.dart';

/// Longer than `serverTimeout`, because a function that was idle starts slowly.
const Duration callableTimeout = Duration(seconds: 25);

/// The trial server sleeps when nobody uses it, and wakes in about a minute.
const Duration trialCallableTimeout = Duration(seconds: 90);

/// The only way to call a Cloud Function. Only data sources use it, and repos
/// turn what it throws into an [AppError] with [guardCallable].
@lazySingleton
class CallableClient {
  CallableClient(this._functions, this._trial);

  final FirebaseFunctions _functions;
  final TrialConfig _trial;
  final StreamController<DateTime> _sessionEnds = StreamController.broadcast();

  /// Fires when any function says that the session of a driver of Gebha has
  /// ended, with the time of that call. A slow answer may be about the session
  /// before this one.
  Stream<DateTime> get sessionEnds => _sessionEnds.stream;

  /// [server] is for a call before sign-in, when `appConfig/trial` cannot be read.
  /// [requestId] is only for the log. A function that needs it gets it in
  /// [data] too.
  Future<Map<String, dynamic>> call(
    String name,
    Map<String, Object?> data, {
    required String requestId,
    Uri? server,
  }) async {
    final startedAt = DateTime.now();
    final watch = Stopwatch()..start();
    try {
      final url = server ?? (await _trial.settings()).functionsUrl;
      final timeout = url == null ? callableTimeout : trialCallableTimeout;
      final options = HttpsCallableOptions(timeout: timeout);
      final callable = url == null
          ? _functions.httpsCallable(name, options: options)
          : _functions.httpsCallableFromUri(
              url.replace(path: '/$name'),
              options: options,
            );
      final result = await callable
          .call<Object?>(data)
          // The plugin's own timeout does not cover getting the user's token.
          .timeout(timeout);
      log('$name [$requestId] answered in ${watch.elapsedMilliseconds} ms');
      return Map<String, dynamic>.from(result.data! as Map);
    } catch (error) {
      log(
        '$name [$requestId] failed after ${watch.elapsedMilliseconds} ms',
        error: error,
      );
      if (callableDetails(error)?['reason'] == 'session-ended') {
        _sessionEnds.add(startedAt);
      }
      rethrow;
    }
  }
}

/// `details` of an error that a function threw on purpose, with its `reason`.
/// Null for every other error.
Map<String, dynamic>? callableDetails(Object error) => switch (error) {
  FirebaseFunctionsException(details: final Map<Object?, Object?> details)
      when details['reason'] is String =>
    {for (final entry in details.entries) '${entry.key}': entry.value},
  _ => null,
};

/// Like [guardApi], for an action that calls a Cloud Function.
Future<ResultApi<T>> guardCallable<T>(
  String operation,
  Future<T> Function() action, {
  String? fallback,
}) async {
  try {
    return Success(await action());
  } catch (error, stackTrace) {
    log('$operation failed', error: error, stackTrace: stackTrace);
    return toCallableError(error, fallback: fallback);
  }
}

AppError<T> toCallableError<T>(Object error, {String? fallback}) {
  if (callableDetails(error) case final details?) {
    final known = _ofReason(details);
    if (known != null) return AppError(known.$1, type: known.$2);
  }
  return toAppError(
    error,
    fallback: fallback,
    // `not-found` is a function that is not deployed. iOS reports a lost
    // connection as `unknown`.
    messageForCode: (code) => switch (code) {
      'not-found' ||
      'internal' ||
      'unknown' ||
      'unimplemented' => texts.errorServiceUnavailable,
      'resource-exhausted' => texts.errorTooManyRequests,
      _ => null,
    },
  );
}

/// The reasons are in `docs/functions.md` of the gebha repo, worded for the driver.
(String, AppErrorType)? _ofReason(Map<String, dynamic> details) =>
    switch (details['reason']) {
      'order-taken' => (texts.errorOrderTaken, AppErrorType.badData),
      'order-changed' => (texts.errorOrderChanged, AppErrorType.badData),
      'bill-pending' => (texts.errorBillPending, AppErrorType.badData),
      'bill-objected' => (texts.errorBillObjected, AppErrorType.badData),
      'photo-missing' => (texts.errorPhotoMissing, AppErrorType.badData),
      'application-incomplete' => (
        texts.errorApplicationIncomplete,
        AppErrorType.badData,
      ),
      'change-pending' => (texts.errorChangePending, AppErrorType.badData),
      'change-replaced' => (texts.errorChangeReplaced, AppErrorType.badData),
      'wrong-code' => (
        _wrongCode(details['attemptsLeft']),
        AppErrorType.badData,
      ),
      'code-locked' => (texts.errorCodeLocked, AppErrorType.unauthorized),
      'errand-changed' => (texts.errorErrandChanged, AppErrorType.badData),
      'errand-locked' => (texts.errorErrandLocked, AppErrorType.badData),
      'offer-closed' => (texts.errorOfferClosed, AppErrorType.badData),
      'wallet-debt' => (_walletDebt(details['owed']), AppErrorType.badData),
      'account-busy' => (texts.errorAccountBusy, AppErrorType.badData),
      'wrong-status' => (texts.errorWrongStatus, AppErrorType.badData),
      'invalid-input' => (texts.errorInvalidInput, AppErrorType.badData),
      'not-allowed' => (texts.errorNotAllowed, AppErrorType.unauthorized),
      _ => null,
    };

String _walletDebt(Object? owed) => switch (owed) {
  final num owed => texts.errorWalletDebt(formatPrice(owed.toInt())),
  _ => texts.errorWalletDebtUnknown,
};

String _wrongCode(Object? attemptsLeft) => switch (attemptsLeft) {
  0 => texts.errorWrongCodeLast,
  final int left => texts.errorWrongCodeTriesLeft(left),
  _ => texts.errorWrongCode,
};
