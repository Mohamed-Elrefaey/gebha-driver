import 'dart:async';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_navigation.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/domain/repo/application_repo_interface.dart';
import 'package:gebha_driver/features/access/domain/use_case/watch_application_use_case.dart';
import 'package:gebha_driver/features/access/presentation/view_model/application_cubit.dart';
import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/domain/repo/notifications_repo_interface.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/is_push_allowed_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/mark_all_read_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/mark_notification_read_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/register_device_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/request_push_permission_once_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/request_push_permission_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/unregister_device_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_notifications_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_opened_push_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_received_push_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_unread_count_use_case.dart';
import 'package:gebha_driver/features/notifications/presentation/notification_opener.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/push_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/push_permission_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/received_push_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/unread_count_cubit.dart';

/// Waits for the review unless a test says otherwise.
class FakeApplicationRepo implements ApplicationRepo {
  /// Never answers when this is null.
  ResultApi<DriverApplication>? application = const Success(
    DriverApplication(status: ApplicationStatus.pending),
  );
  int watches = 0;
  final _changes = StreamController<void>.broadcast(sync: true);

  void send(ResultApi<DriverApplication> application) {
    this.application = application;
    _changes.add(null);
  }

  void change(DriverApplication application) => send(Success(application));

  @override
  Stream<ResultApi<DriverApplication>> watchApplication() {
    watches++;
    return _live(_changes.stream, () => application);
  }
}

/// Marking as read changes the list and sends it again, as Firestore does.
class FakeNotificationsRepo implements NotificationsRepo {
  /// Null keeps the inbox loading.
  List<AppNotification>? items = const [];
  String? error;
  final _changes = StreamController<void>.broadcast(sync: true);

  void change(List<AppNotification>? items) {
    this.items = items;
    _changes.add(null);
  }

  Stream<ResultApi<T>> _watch<T>(T Function(List<AppNotification>) read) =>
      _live(_changes.stream, () {
        if (error case final error?) return AppError(error);
        final items = this.items;
        return items == null ? null : Success(read(items));
      });

  @override
  Stream<ResultApi<List<AppNotification>>> watchNotifications() =>
      _watch((items) => items);

  @override
  Stream<ResultApi<int>> watchUnreadCount() =>
      _watch((items) => items.where((item) => !item.isRead).length);

  @override
  Future<ResultApi<void>> markRead(String id) async {
    _read((item) => item.id == id);
    return const Success(null);
  }

  @override
  Future<ResultApi<void>> markAllRead() async {
    _read((_) => true);
    return const Success(null);
  }

  void _read(bool Function(AppNotification) test) => change([
    for (final item in items ?? const <AppNotification>[])
      AppNotification(
        id: item.id,
        target: item.target,
        title: item.title,
        body: item.body,
        createdAt: item.createdAt,
        isRead: item.isRead || test(item),
      ),
  ]);
}

class FakePushRepo implements PushRepo {
  /// Messages that arrive while the app is open.
  final received = StreamController<PushMessage>.broadcast();

  @override
  Stream<PushMessage> watchReceived() => received.stream;

  bool allowed = true;
  bool allowsWhenAsked = true;
  bool _wasAsked = false;

  /// How many times the system dialog was shown.
  int requests = 0;
  bool isRegistered = false;
  int registrations = 0;
  int unregistrations = 0;

  /// Runs while the device is being removed.
  void Function()? onUnregister;

  /// The tapped message that started the app. Given only once.
  NotificationTarget? launch;
  final _opened = StreamController<NotificationTarget>.broadcast();

  void tap(NotificationTarget target) => _opened.add(target);

  @override
  Future<ResultApi<void>> registerDevice() async {
    isRegistered = true;
    registrations++;
    return const Success(null);
  }

  @override
  Future<ResultApi<void>> unregisterDevice() async {
    onUnregister?.call();
    isRegistered = false;
    unregistrations++;
    return const Success(null);
  }

  @override
  Future<ResultApi<bool>> isAllowed() async => Success(allowed);

  @override
  Future<ResultApi<bool>> requestPermission() async {
    requests++;
    _wasAsked = true;
    return Success(allowed = allowsWhenAsked);
  }

  @override
  Future<ResultApi<bool>> requestPermissionOnce() =>
      _wasAsked ? isAllowed() : requestPermission();

  @override
  Stream<NotificationTarget> watchOpened() => Stream.multi((controller) {
    if (launch case final target?) controller.add(target);
    launch = null;
    final subscription = _opened.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });
}

/// Sends what [read] gives now and after every change, except null.
Stream<T> _live<T extends Object>(Stream<void> changes, T? Function() read) =>
    Stream.multi((controller) {
      void send() {
        if (read() case final value?) controller.add(value);
      }

      send();
      final subscription = changes.listen((_) => send());
      controller.onCancel = subscription.cancel;
    });

/// Registers the application, the inbox and push messages.
void registerAccess(
  Session session,
  AppNavigation navigation, {
  required FakeApplicationRepo application,
  required FakeNotificationsRepo notifications,
  required FakePushRepo push,
}) {
  serviceLocator
    ..registerFactory(
      () => ApplicationCubit(WatchApplicationUseCase(application), session),
    )
    ..registerFactory(() => NotificationOpener(session, navigation))
    ..registerFactory(() => UnregisterDeviceUseCase(push))
    ..registerFactory(
      () => NotificationsCubit(
        WatchNotificationsUseCase(notifications),
        MarkNotificationReadUseCase(notifications),
        MarkAllReadUseCase(notifications),
      ),
    )
    ..registerFactory(
      () => UnreadCountCubit(WatchUnreadCountUseCase(notifications)),
    )
    ..registerFactory(
      () => PushCubit(
        RegisterDeviceUseCase(push),
        WatchOpenedPushUseCase(push),
        MarkNotificationReadUseCase(notifications),
        RequestPushPermissionOnceUseCase(push),
      ),
    )
    ..registerFactory(
      () => ReceivedPushCubit(
        WatchReceivedPushUseCase(push),
        WatchNotificationsUseCase(notifications),
      ),
    )
    ..registerFactory(
      () => PushPermissionCubit(
        IsPushAllowedUseCase(push),
        RequestPushPermissionUseCase(push),
      ),
    );
}
