sealed class ResultApi<T> {
  const ResultApi();
}

class Success<T> extends ResultApi<T> {
  final T data;
  const Success(this.data);
}

/// Why an operation failed, for code that reacts to more than the message.
enum AppErrorType {
  noInternet,
  timeout,
  unauthorized,
  badData,

  /// Also any failure that has no better type.
  server,
}

class AppError<T> extends ResultApi<T> {
  /// In the app's language, ready to show to the user.
  final String messageError;
  final AppErrorType type;
  const AppError(this.messageError, {this.type = AppErrorType.server});
}
