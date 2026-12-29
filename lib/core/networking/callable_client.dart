import 'dart:async';
import 'dart:developer';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:injectable/injectable.dart';

/// Longer than `serverTimeout`, because a function that was idle starts slowly.
const Duration callableTimeout = Duration(seconds: 25);

/// The trial server sleeps when nobody uses it, and wakes in about a minute.
const Duration trialCallableTimeout = Duration(seconds: 90);

/// The only way to call a Cloud Function. Only data sources use it, and repos
/// turn what it throws into an [AppError] with [guardCallable].
@lazySingleton
class CallableClient {
  const CallableClient(this._functions, this._trial);

  final FirebaseFunctions _functions;
  final TrialConfig _trial;

  /// [requestId] is only for the log. A function that needs it gets it in
  /// [data] too.
  Future<Map<String, dynamic>> call(
    String name,
    Map<String, Object?> data, {
    required String requestId,
  }) async {
    final watch = Stopwatch()..start();
    try {
      final server = (await _trial.settings()).functionsUrl;
      final timeout = server == null ? callableTimeout : trialCallableTimeout;
      final options = HttpsCallableOptions(timeout: timeout);
      final callable = server == null
          ? _functions.httpsCallable(name, options: options)
          : _functions.httpsCallableFromUri(
              server.replace(path: '/$name'),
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
      'not-found' || 'internal' || 'unknown' || 'unimplemented' =>
        'الخدمة مش متاحة دلوقتي، اتأكد من الإنترنت وجرّب كمان شوية',
      'resource-exhausted' => 'طلبت كتير ورا بعض، استنى شوية وجرّب تاني',
      _ => null,
    },
  );
}

/// The reasons are in `docs/functions.md` of the gebha repo, worded for the driver.
(String, AppErrorType)? _ofReason(
  Map<String, dynamic> details,
) => switch (details['reason']) {
  'order-taken' => (
    'سواق تاني سبقك وقبل الطلب ده، شوف طلب غيره',
    AppErrorType.badData,
  ),
  'bill-pending' => (
    'اكتب الحساب الأول، ولو محتاج موافقة استنى رد العميل',
    AppErrorType.badData,
  ),
  'photo-missing' => (
    'لازم صورة الفاتورة قبل التسليم، صوّرها من شاشة «عدّل الحساب»',
    AppErrorType.badData,
  ),
  'application-incomplete' => (
    'طلبك ناقص، كمّل البيانات والصور وابعته تاني',
    AppErrorType.badData,
  ),
  'change-pending' => (
    'استنى رد العميل على البديل، أو اسحب الاقتراح',
    AppErrorType.badData,
  ),
  'change-replaced' => (
    'الاقتراح ده اتغيّر، راجع آخر حاجة في الطلب',
    AppErrorType.badData,
  ),
  'wrong-code' => (_wrongCode(details['attemptsLeft']), AppErrorType.badData),
  'code-locked' => (
    'الكود اتقفل بعد محاولات كتير، كلّم الدعم',
    AppErrorType.unauthorized,
  ),
  'errand-changed' => (
    'العميل عدّل الطلب، اقرا التفاصيل الجديدة وابعت عرضك تاني',
    AppErrorType.badData,
  ),
  'errand-locked' => (
    'الطلب ده اتقفل على التغيير، راجع آخر حالة',
    AppErrorType.badData,
  ),
  'offer-closed' => ('العرض ده اتقفل ومبقاش متاح', AppErrorType.badData),
  'wrong-status' => ('حالة الطلب اتغيّرت، راجع آخر حالة', AppErrorType.badData),
  'invalid-input' => (
    'فيه بيانات مش صحيحة، راجعها وجرّب تاني',
    AppErrorType.badData,
  ),
  'not-allowed' => ('مش مسموح لك بالعملية دي', AppErrorType.unauthorized),
  _ => null,
};

String _wrongCode(Object? attemptsLeft) => switch (attemptsLeft) {
  0 => 'الكود مش صحيح، والمحاولات خلصت. كلّم الدعم',
  final int left => 'الكود مش صحيح، فاضل لك $left محاولات',
  _ => 'الكود مش صحيح',
};
