import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/mark_all_read_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/mark_notification_read_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_notifications_use_case.dart';

/// The state is null until [load] is called.
@injectable
class NotificationsCubit extends Cubit<BaseState<List<AppNotification>>?> {
  NotificationsCubit(this._watchNotifications, this._markRead, this._markAll)
    : super(null);

  final WatchNotificationsUseCase _watchNotifications;
  final MarkNotificationReadUseCase _markRead;
  final MarkAllReadUseCase _markAll;

  StreamSubscription<void>? _subscription;

  /// Starts listening, or starts again on a retry.
  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchNotifications().listen(
      (result) => emit(switch (result) {
        Success(:final data) => SuccessState(data),
        AppError(:final messageError) => ErrorState(messageError),
      }),
    );
  }

  /// The list shows the change by itself. A failure is not worth a message,
  /// because the notification only stays unread.
  void markRead(AppNotification notification) {
    if (!notification.isRead) unawaited(_markRead(notification.id));
  }

  /// The error message, or null when it worked.
  Future<String?> markAllRead() async => switch (await _markAll()) {
    Success() => null,
    AppError(:final messageError) => messageError,
  };

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
