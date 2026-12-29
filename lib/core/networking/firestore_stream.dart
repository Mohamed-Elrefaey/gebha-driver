import 'dart:async';
import 'dart:developer';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';

extension FirestoreStream<T> on Stream<T> {
  /// Turns the stream's errors into [AppError]s.
  Stream<ResultApi<T>> toResults(String operation) => transform(
    StreamTransformer.fromHandlers(
      handleData: (data, sink) => sink.add(Success(data)),
      handleError: (error, stackTrace, sink) {
        log('$operation failed', error: error, stackTrace: stackTrace);
        sink.add(toAppError(error, fallback: texts.errorLoadData));
      },
    ),
  );
}
