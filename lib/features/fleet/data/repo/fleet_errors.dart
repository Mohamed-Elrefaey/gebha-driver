import 'dart:developer';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/utils/formatters.dart';

/// Like `guardCallable`, for the functions of Gebha's own drivers. Their reasons
/// are in `docs/fleet_api.md` of the gebha repo, and some mean something else for
/// an order.
Future<ResultApi<T>> guardFleet<T>(
  String operation,
  Future<T> Function() action, {
  String? fallback,
}) async {
  try {
    return Success(await action());
  } catch (error, stackTrace) {
    log('$operation failed', error: error, stackTrace: stackTrace);
    return toFleetError(error, fallback: fallback);
  }
}

AppError<T> toFleetError<T>(Object error, {String? fallback}) {
  final details = callableDetails(error);
  final message = switch (details?['reason']) {
    'code-invalid' => _invalidCode(details?['attemptsLeft']),
    'code-locked' => _lockedCode(details?['until']),
    'service-disabled' => texts.errorFleetOff,
    'session-ended' => texts.fleetSessionEnded,
    'open-order' => texts.errorOpenOrder,
    'wrong-status' => texts.errorShiftChanged,
    'photo-missing' => texts.errorShiftPhotoMissing,
    'photos-unavailable' => texts.errorPhotosUnavailable,
    'odometer-low' => _lowOdometer(details?['lastKm']),
    'odometer-jump' => _odometerJump(details?['lastKm']),
    'expense-pending' => texts.errorExpensePending,
    'deposit-pending' => texts.errorDepositPending,
    'amount-changed' => texts.errorAmountChanged,
    _ => null,
  };
  if (message == null) return toCallableError(error, fallback: fallback);
  return AppError(
    message,
    type: details?['reason'] == 'session-ended'
        ? AppErrorType.unauthorized
        : AppErrorType.badData,
  );
}

String _invalidCode(Object? attemptsLeft) => switch (attemptsLeft) {
  final int left => texts.errorShiftCodeTriesLeft(left),
  _ => texts.errorShiftCode,
};

String _lockedCode(Object? until) => switch (until) {
  final int until => texts.errorShiftCodeLockedUntil(
    formatTime(DateTime.fromMillisecondsSinceEpoch(until)),
  ),
  _ => texts.errorShiftCodeLocked,
};

String _lowOdometer(Object? lastKm) => switch (lastKm) {
  final int km => texts.errorOdometerLow(formatOdometer(km)),
  _ => texts.errorOdometerWrong,
};

String _odometerJump(Object? lastKm) => switch (lastKm) {
  final int km => texts.errorOdometerJump(formatOdometer(km)),
  _ => texts.errorOdometerWrong,
};
