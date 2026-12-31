import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/mark_notification_read_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/register_device_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/request_push_permission_once_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_opened_push_use_case.dart';

/// Lives while a user is signed in. Its state is the last tapped push message,
/// and null until one is tapped.
@injectable
class PushCubit extends Cubit<BaseState<NotificationTarget>?> {
  PushCubit(
    this._registerDevice,
    this._watchOpened,
    this._markRead,
    this._requestPermissionOnce,
  ) : super(null);

  final RegisterDeviceUseCase _registerDevice;
  final WatchOpenedPushUseCase _watchOpened;
  final MarkNotificationReadUseCase _markRead;
  final RequestPushPermissionOnceUseCase _requestPermissionOnce;

  StreamSubscription<void>? _subscription;

  /// Does not ask for permission. A device without it is saved too, so messages
  /// arrive as soon as the driver allows them.
  void start() {
    unawaited(_registerDevice());
    unawaited(_subscription?.cancel());
    _subscription = _watchOpened().listen(open);
  }

  /// Also for a tap on the message that the app shows itself.
  void open(NotificationTarget target) {
    // That message can outlive the session.
    if (isClosed) return;
    if (target.notificationId case final id?) unawaited(_markRead(id));
    emit(SuccessState(target));
  }

  /// Called when there is something to wait for: the review, or orders.
  void askPermission() => unawaited(_requestPermissionOnce());

  /// For what the screen shows already.
  void markRead(NotificationTarget target) {
    if (target.notificationId case final id?) unawaited(_markRead(id));
  }

  /// The messages of this device follow the language of the app.
  void languageChanged() => unawaited(_registerDevice());

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
