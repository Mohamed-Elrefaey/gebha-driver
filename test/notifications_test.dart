import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/presentation/view/screens/waiting_approval_screen.dart';
import 'package:gebha_driver/features/app_section/view/app_section_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:gebha_driver/features/notifications/data/model/app_notification_dto.dart';
import 'package:gebha_driver/features/notifications/data/repo/notifications_data_source_imp.dart';
import 'package:gebha_driver/features/notifications/data/repo/push_data_source_imp.dart';
import 'package:gebha_driver/features/notifications/data/repo/push_repo_imp.dart';
import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_data_source_interface.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_notifications_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_received_push_use_case.dart';
import 'package:gebha_driver/features/notifications/presentation/view/widget/notification_card.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/received_push_cubit.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_access.dart';
import 'fakes.dart';

class _FakePushDataSource implements PushDataSource {
  String? token = 't1';
  final changes = StreamController<String>.broadcast(sync: true);
  final opened = StreamController<NotificationTarget>.broadcast(sync: true);
  final Set<String> devices = {};
  NotificationTarget? launch;
  bool isOffline = false;
  int deletedTokens = 0;
  int requests = 0;
  bool wasAsked = false;

  @override
  Future<String?> getToken() async => token;
  @override
  Stream<String> get tokenChanges => changes.stream;
  @override
  Future<void> saveDevice(String token) async => devices.add(token);
  @override
  Future<void> deleteDevice(String token) async {
    if (isOffline) throw TimeoutException('offline');
    devices.remove(token);
  }

  @override
  Future<void> deleteToken() async {
    if (isOffline) throw TimeoutException('offline');
    deletedTokens++;
  }

  @override
  Future<bool> isAllowed() async => false;
  @override
  Future<bool> requestPermission() async {
    if (isOffline) throw Exception('no dialog');
    requests++;
    return true;
  }

  @override
  Future<bool> wasPermissionAsked() async => wasAsked;
  @override
  Future<void> markPermissionAsked() async => wasAsked = true;
  @override
  Future<NotificationTarget?> takeLaunchTarget() async => launch;
  @override
  Stream<NotificationTarget> get openedTargets => opened.stream;

  final received = StreamController<PushMessage>.broadcast(sync: true);
  @override
  Stream<PushMessage> get receivedMessages => received.stream;
}

class _FakeAuth extends Fake implements FirebaseAuth {}

class _FakeFirestore extends Fake implements FirebaseFirestore {}

/// Gives a new token after the old one is deleted.
class _FakeMessaging extends Fake implements FirebaseMessaging {
  bool isOffline = false;
  int _deleted = 0;

  @override
  Future<String?> getToken({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async => 'token$_deleted';

  @override
  Future<void> deleteToken() async {
    if (isOffline) throw Exception('offline');
    _deleted++;
  }
}

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'mona';
}

class _SignedInAuth extends Fake implements FirebaseAuth {
  @override
  User get currentUser => _FakeUser();
}

/// Answers every list with nothing, and keeps the filters and what is written.
class _RecordingFirestore extends Fake implements FirebaseFirestore {
  final Map<Object, Object?> filters = {};
  final List<Map<String, dynamic>> written = [];

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _RecordingCollection(this);
}

// ignore: subtype_of_sealed_class
class _RecordingDocument extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _RecordingDocument(this._firestore);

  final _RecordingFirestore _firestore;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _RecordingCollection(_firestore);
  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async =>
      _firestore.written.add(data);
}

// ignore: subtype_of_sealed_class
class _RecordingCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _RecordingCollection(this._firestore);

  final _RecordingFirestore _firestore;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _RecordingDocument(_firestore);

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) {
    _firestore.filters[field] = isEqualTo;
    return this;
  }

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => this;
  @override
  Query<Map<String, dynamic>> limit(int limit) => this;
  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();
}

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  AppNotification notification(
    String id, {
    // Old enough to show no alert over the screen.
    Duration age = const Duration(hours: 1),
    bool isRead = false,
    NotificationType type = NotificationType.general,
    String? orderId,
    String? errandId,
  }) => AppNotification(
    id: id,
    target: NotificationTarget(
      type: type,
      orderId: orderId,
      errandId: errandId,
    ),
    title: 'عنوان $id',
    body: 'نص',
    createdAt: DateTime.now().subtract(age),
    isRead: isRead,
  );

  RouteSettings topRoute() {
    late RouteSettings top;
    app.navigation.navigatorKey.currentState!.popUntil((route) {
      top = route.settings;
      return true;
    });
    return top;
  }

  /// Leaves the inbox loading when there is nothing to show yet.
  Future<void> openInbox(WidgetTester tester) async {
    await app.open(tester, access: AccountAccess.driver);
    await tester.tap(find.byTooltip('الإشعارات'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('the bell counts the unread ones on every tab', (tester) async {
    app.notifications.items = [
      notification('1'),
      notification('2', isRead: true),
    ];
    await app.open(tester, access: AccountAccess.driver);
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isTrue);
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('1')),
      findsOneWidget,
    );
    await tapText(tester, 'حسابي');
    expect(find.byTooltip('الإشعارات'), findsOneWidget);
    await app.notifications.markAllRead();
    await tester.pumpAndSettle();
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
  });

  testWidgets('the inbox loads as cards, then groups by day', (tester) async {
    app.notifications.items = null;
    await openInbox(tester);
    expect(find.byType(NotificationCardSkeleton), findsWidgets);

    app.notifications.change([
      notification('1'),
      notification('2', age: const Duration(days: 1)),
      notification('3', age: const Duration(days: 9)),
    ]);
    await tester.pumpAndSettle();
    expect(find.byType(Skeleton), findsNothing);
    for (final day in ['النهاردة', 'امبارح', 'قبل كده']) {
      expect(find.text(day), findsOneWidget, reason: day);
    }

    await tapText(tester, 'قراءة الكل');
    expect(app.notifications.items!.every((item) => item.isRead), isTrue);
    expect(find.text('قراءة الكل'), findsNothing);
  });

  testWidgets('the orders filter leaves the rest out', (tester) async {
    app.notifications.items = [
      notification('order', type: NotificationType.order, orderId: 'o1'),
      notification('errand', type: NotificationType.errand, errandId: 'e1'),
      notification('review', type: NotificationType.driverReview),
      notification('general'),
    ];
    await openInbox(tester);
    expect(find.text('الفلوس'), findsNothing);
    expect(find.byType(NotificationCard), findsNWidgets(4));
    await tapText(tester, 'الطلبات');
    expect(find.byType(NotificationCard), findsNWidgets(2));
    expect(find.text('عنوان review'), findsNothing);

    app.notifications.change([notification('general')]);
    await tester.pumpAndSettle();
    expect(find.text('مفيش إشعارات لسه'), findsOneWidget);
    await tapText(tester, 'الكل');
    expect(find.text('عنوان general'), findsOneWidget);
  });

  testWidgets('empty and failed inboxes say so', (tester) async {
    await openInbox(tester);
    expect(find.text('مفيش إشعارات لسه'), findsOneWidget);
    app.notifications
      ..error = 'فشل'
      ..change([]);
    await tester.pumpAndSettle();
    expect(find.text('فشل'), findsOneWidget);
    app.notifications.error = null;
    await tapText(tester, 'جرّب تاني');
    expect(find.text('مفيش إشعارات لسه'), findsOneWidget);
  });

  const targets = {
    NotificationTarget(type: NotificationType.order, orderId: 'o1'): (
      AppRoutes.order,
      'o1',
    ),
    NotificationTarget(type: NotificationType.chat, orderId: 'o2'): (
      AppRoutes.chat,
      'o2',
    ),
    NotificationTarget(type: NotificationType.errand, errandId: 'e1'): (
      AppRoutes.errand,
      'e1',
    ),
    NotificationTarget(type: NotificationType.general): (
      AppRoutes.notifications,
      null,
    ),
    NotificationTarget(type: NotificationType.availableOrder, orderId: 'o3'): (
      AppRoutes.availableOrder,
      'o3',
    ),
    // Without its id there is nothing to open.
    NotificationTarget(type: NotificationType.order): (
      AppRoutes.notifications,
      null,
    ),
  };
  for (final MapEntry(key: target, value: (name, arguments))
      in targets.entries) {
    testWidgets('a tapped ${target.type.name} push opens $name', (
      tester,
    ) async {
      // The order screen then says so, which is enough here.
      app.orders.listError = 'الطلب مش موجود';
      await app.open(tester, access: AccountAccess.driver);
      app.push.tap(target);
      await tester.pumpAndSettle();
      expect((topRoute().name, topRoute().arguments), (name, arguments));
      expect(tester.takeException(), isNull);

      // A second tap does not open it twice.
      app.push.tap(target);
      await tester.pumpAndSettle();
      app.navigation.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(topRoute().name, AppRoutes.home);
    });
  }

  testWidgets('a tap in the inbox marks it as read and opens it', (
    tester,
  ) async {
    app.notifications.items = [
      notification('1', type: NotificationType.errand, errandId: 'e7'),
      notification('2'),
    ];
    await openInbox(tester);
    await tapText(tester, 'عنوان 2');
    expect(topRoute().name, AppRoutes.notifications);
    expect(app.notifications.items![1].isRead, isTrue);
    await tapText(tester, 'عنوان 1');
    expect((topRoute().name, topRoute().arguments), (AppRoutes.errand, 'e7'));
    expect(app.notifications.items![0].isRead, isTrue);
  });

  testWidgets('a push that starts the app opens after the splash', (
    tester,
  ) async {
    app.notifications.items = [notification('n1')];
    // The chat then says so, which is enough here.
    app.orders.listError = 'الطلب مش موجود';
    app.push.launch = const NotificationTarget(
      type: NotificationType.chat,
      orderId: 'o1',
      notificationId: 'n1',
    );
    app.session.onServer = AccountAccess.driver;
    app.session.access = AccountAccess.unknown;
    await app.start(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(topRoute().name, AppRoutes.splash);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect((topRoute().name, topRoute().arguments), (AppRoutes.chat, 'o1'));
    expect(app.notifications.items!.single.isRead, isTrue);
  });

  testWidgets('a review push reads the role and opens the start screen', (
    tester,
  ) async {
    const review = NotificationTarget(type: NotificationType.driverReview);
    app.push.launch = review;
    await app.open(tester, access: AccountAccess.notDriver);
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);

    app.session.onServer = AccountAccess.driver;
    app.push.tap(review);
    await tester.pumpAndSettle();
    expect(find.byType(AppSectionScreen), findsOneWidget);
    expect(find.byType(WaitingApprovalScreen), findsNothing);
  });

  testWidgets('an account under review gets messages, but opens no orders', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.notDriver);
    expect(app.push.isRegistered, isTrue);
    expect(app.push.requests, 1);
    app.push.tap(
      const NotificationTarget(type: NotificationType.order, orderId: 'o1'),
    );
    await tester.pumpAndSettle();
    expect(topRoute().name, AppRoutes.waitingApproval);
    expect(
      app.navigation.navigatorKey.currentState!.canPop(),
      isFalse,
      reason: 'no second waiting screen',
    );

    // Home does not ask again.
    app.session.onServer = AccountAccess.driver;
    app.application.change(
      const DriverApplication(status: ApplicationStatus.approved),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppSectionScreen), findsOneWidget);
    expect(app.push.isRegistered, isTrue);
    expect(app.push.requests, 1);
  });

  testWidgets('a refused permission can be given from the inbox', (
    tester,
  ) async {
    app.push
      ..allowed = false
      ..allowsWhenAsked = false;
    await openInbox(tester);
    expect(app.push.requests, 1);
    app.push.allowsWhenAsked = true;
    await tapText(tester, 'فعّل الإشعارات');
    expect(app.push.requests, 2);
    expect(find.text('فعّل الإشعارات'), findsNothing);
  });

  testWidgets('sign-out removes the device while still signed in', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    AccountAccess? during;
    app.push.onUnregister = () => during = app.session.access;
    await tapText(tester, 'حسابي');
    // Sign-out is under the floating tab bar until the list is at its end.
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();

    app.session.signOutResult = const AppError('فشل');
    await tapText(tester, 'تسجيل الخروج');
    expect(app.push.isRegistered, isTrue, reason: 'still signed in');

    app.session.signOutResult = const Success(null);
    await tapText(tester, 'تسجيل الخروج');
    expect(during, AccountAccess.driver);
    expect(app.push.isRegistered, isFalse);
    expect(app.push.unregistrations, 2);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a session ended by the server stops the messages too', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    app.session.end('الحساب ده موقوف');
    await tester.pumpAndSettle();
    expect(app.push.isRegistered, isFalse);
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('the inbox fits a small screen, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      app.push
        ..allowed = false
        ..allowsWhenAsked = false;
      app.notifications.items = [
        for (final type in NotificationType.values)
          AppNotification(
            id: type.name,
            target: NotificationTarget(type: type),
            title: 'العميل اختار عرضك وعايزك تبدأ في أسرع وقت',
            body: 'مستنيين الدفع، ما تبدأش غير لما نقولك إن الفلوس وصلت. ' * 3,
            createdAt: DateTime.now().subtract(const Duration(hours: 1)),
            isRead: type == NotificationType.chat,
          ),
      ];
      await app.open(
        tester,
        access: AccountAccess.driver,
        theme: theme,
        language: language,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(texts.notifications));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('a push while the app is open shows at the top, and a tap '
      'opens it', (tester) async {
    // The screens then say so, which is enough here.
    app.orders.listError = 'الطلب مش موجود';
    final alerts = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('gebha/alert'),
      (call) async {
        if (call.method == 'play') alerts.add(call);
        return null;
      },
    );
    app.notifications.items = [notification('1')];
    await app.open(tester, access: AccountAccess.driver);
    app.push.received.add(
      const PushMessage(
        title: 'طلب جديد',
        body: 'من بنها',
        target: NotificationTarget(
          type: NotificationType.availableOrder,
          orderId: 'o7',
          notificationId: '1',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('طلب جديد'), findsOneWidget);
    expect(tester.getBottomLeft(find.byType(AppToastCard)).dy, lessThan(200));
    expect(alerts, hasLength(1));
    expect(topRoute().name, AppRoutes.home, reason: 'it waits for a tap');
    expect(app.notifications.items!.single.isRead, isFalse);

    await tester.tap(find.text('من بنها'));
    await tester.pumpAndSettle();
    expect(find.byType(AppToastCard), findsNothing);
    expect(
      (topRoute().name, topRoute().arguments),
      (AppRoutes.availableOrder, 'o7'),
    );
    expect(app.notifications.items!.single.isRead, isTrue);
  });

  testWidgets('a chat message shows no banner over its own chat', (
    tester,
  ) async {
    PushMessage from(String orderId) => PushMessage(
      title: 'رسالة',
      body: 'على $orderId',
      target: NotificationTarget(type: NotificationType.chat, orderId: orderId),
    );
    // The screens then say so, which is enough here.
    app.orders.listError = 'الطلب مش موجود';
    await app.open(tester, access: AccountAccess.driver);
    app.push.tap(
      const NotificationTarget(type: NotificationType.chat, orderId: 'o1'),
    );
    await tester.pumpAndSettle();
    expect(topRoute().name, AppRoutes.chat);
    app.push.received.add(from('o1'));
    await tester.pumpAndSettle();
    expect(find.byType(AppToastCard), findsNothing);

    app.push.received.add(from('o2'));
    await tester.pumpAndSettle();
    expect(find.text('على o2'), findsOneWidget);
    AppToast.hide();
    await tester.pumpAndSettle();
  });

  test('received messages reach the app until it stops listening', () async {
    final source = _FakePushDataSource();
    final seen = <PushMessage>[];
    final cubit = ReceivedPushCubit(
      WatchReceivedPushUseCase(PushRepoImpl(source)),
      WatchNotificationsUseCase(FakeNotificationsRepo()),
    )..start();
    cubit.stream.listen((state) {
      if (state is SuccessState<PushMessage>) seen.add(state.data);
    });
    const message = PushMessage(
      title: 'ع',
      body: 'ن',
      target: NotificationTarget(type: NotificationType.general),
    );
    source.received
      ..addError(Exception('unreadable'))
      ..add(message);
    await pumpEventQueue();
    expect(seen, [message]);
    await cubit.close();
    expect(source.received.hasListener, isFalse);
  });

  test('an alert shows once, from the push or the inbox', () async {
    final inbox = FakeNotificationsRepo();
    final push = FakePushRepo();
    final cubit = ReceivedPushCubit(
      WatchReceivedPushUseCase(push),
      WatchNotificationsUseCase(inbox),
    )..start();
    final seen = <String>[];
    cubit.stream.listen((state) {
      if (state is SuccessState<PushMessage>) seen.add(state.data.body);
    });
    final now = DateTime.now();
    AppNotification entry(
      String id,
      String body,
      DateTime at, {
      bool isRead = false,
    }) => AppNotification(
      id: id,
      target: NotificationTarget(
        type: NotificationType.order,
        notificationId: id,
      ),
      title: 'ع',
      body: body,
      createdAt: at,
      isRead: isRead,
    );
    PushMessage pushOf(AppNotification entry) =>
        PushMessage(title: entry.title, body: entry.body, target: entry.target);

    // An old one is no news.
    final old = entry('old', 'قديم', now.subtract(const Duration(hours: 1)));
    inbox.change([old]);
    final first = entry('chat', 'أول رسالة', now);
    push.received.add(pushOf(first));
    await pumpEventQueue();
    inbox.change([first, old]);
    // Reading it is not a new message.
    inbox.change([entry('chat', 'أول رسالة', now, isRead: true), old]);
    final second = entry(
      'chat',
      'تاني رسالة',
      now.add(const Duration(seconds: 1)),
    );
    inbox.change([second, old]);
    await pumpEventQueue();
    push.received.add(pushOf(second));
    await pumpEventQueue();
    expect(seen, ['أول رسالة', 'تاني رسالة']);
    await cubit.close();
  });

  test('a push message without a title or a body is left out', () {
    PushMessage? read(RemoteNotification? notification) =>
        AppNotificationDto.fromPush(
          RemoteMessage(
            notification: notification,
            data: const {'type': 'chat', 'orderId': 'o1'},
          ),
        );
    final message = read(const RemoteNotification(title: 'ع', body: 'ن'))!;
    expect((message.title, message.body), ('ع', 'ن'));
    expect(message.target.type, NotificationType.chat);
    expect(message.target.orderId, 'o1');
    expect(read(null), isNull);
    expect(read(const RemoteNotification(title: 'ع')), isNull);
    expect(read(const RemoteNotification(title: ' ', body: 'ن')), isNull);
  });

  test('a token that could not be deleted is replaced later', () async {
    SharedPreferences.setMockInitialValues({});
    final messaging = _FakeMessaging();
    final source = FirebasePushDataSource(
      _FakeAuth(),
      _FakeFirestore(),
      messaging,
    );
    expect(await source.getToken(), 'token0');
    messaging.isOffline = true;
    await expectLater(source.deleteToken(), throwsException);
    messaging.isOffline = false;
    expect(await source.getToken(), 'token1');
    expect(await source.wasPermissionAsked(), isFalse);
    await source.markPermissionAsked();
    expect(await source.wasPermissionAsked(), isTrue);
  });

  test('the inbox and the device are only of the driver app', () async {
    for (final watch in [
      (FirebaseNotificationsDataSource source) => source.watchNotifications(),
      (FirebaseNotificationsDataSource source) => source.watchUnreadCount(),
    ]) {
      final firestore = _RecordingFirestore();
      await watch(FirebaseNotificationsDataSource(_SignedInAuth(), firestore))
          .drain<void>();
      expect(firestore.filters['userId'], 'mona');
      expect(firestore.filters['app'], 'driver');
    }

    final firestore = _RecordingFirestore();
    await FirebasePushDataSource(
      _SignedInAuth(),
      firestore,
      _FakeMessaging(),
    ).saveDevice('t1');
    expect(firestore.written.single['app'], 'driver');
  });

  test('the device is saved with the language of the app', () async {
    addTearDown(
      () => AppTexts.current = lookupAppLocalizations(LocaleCubit.fallback),
    );
    final firestore = _RecordingFirestore();
    final source = FirebasePushDataSource(
      _SignedInAuth(),
      firestore,
      _FakeMessaging(),
    );
    await source.saveDevice('t1');
    AppTexts.current = lookupAppLocalizations(LocaleCubit.english);
    await source.saveDevice('t1');
    expect(firestore.written.map((device) => device['language']), ['ar', 'en']);
  });

  for (final access in [AccountAccess.driver, AccountAccess.notDriver]) {
    testWidgets('another language saves the device again, ${access.name}', (
      tester,
    ) async {
      await app.open(tester, access: access);
      expect(app.push.registrations, 1);
      await app.locale.choose(LocaleCubit.english);
      await tester.pumpAndSettle();
      expect(app.push.registrations, 2);
    });
  }

  test('the device follows its token until sign-out', () async {
    final source = _FakePushDataSource()..token = null;
    final repo = PushRepoImpl(source);
    // As on iOS, where the token can come later.
    expect(await repo.registerDevice(), isA<Success<void>>());
    expect(source.devices, isEmpty);
    source.changes.add('t2');
    await pumpEventQueue();
    expect(source.devices, {'t2'});

    expect(await repo.unregisterDevice(), isA<Success<void>>());
    expect(source.devices, isEmpty);
    expect(source.deletedTokens, 1);
    source.changes.add('t3');
    await pumpEventQueue();
    expect(source.devices, isEmpty);
  });

  test('permission is asked once, and failures do not count', () async {
    final source = _FakePushDataSource()..isOffline = true;
    final repo = PushRepoImpl(source);
    expect(await repo.requestPermissionOnce(), isA<AppError<bool>>());
    source.isOffline = false;
    await repo.requestPermissionOnce();
    await repo.requestPermissionOnce();
    expect(source.requests, 1);
    await repo.requestPermission();
    expect(source.requests, 2);
  });

  test('the message that opened the app comes with later taps', () async {
    const launch = NotificationTarget(type: NotificationType.general);
    const later = NotificationTarget(type: NotificationType.order);
    final source = _FakePushDataSource()..launch = launch;
    final seen = <NotificationTarget>[];
    final subscription = PushRepoImpl(source).watchOpened().listen(seen.add);
    await pumpEventQueue();
    source.opened.add(later);
    await pumpEventQueue();
    expect(seen, [launch, later]);
    await subscription.cancel();
    expect(source.opened.hasListener, isFalse);
  });

  test('an entry is read in the language of the app', () {
    addTearDown(
      () => AppTexts.current = lookupAppLocalizations(LocaleCubit.fallback),
    );
    final data = {
      'title': 'طلبك وصل',
      'body': 'طلبك رقم 7 اتسلّم',
      'en': {
        'title': 'Your order has arrived',
        'body': 'Order 7 was delivered',
      },
      'type': 'order',
      'createdAt': Timestamp.now(),
      'readAt': null,
    };
    (String, String) read(Map<String, dynamic> data) {
      final entry = AppNotificationDto.fromMap('n', data)!;
      return (entry.title, entry.body);
    }

    const arabic = ('طلبك وصل', 'طلبك رقم 7 اتسلّم');
    expect(read(data), arabic);
    AppTexts.current = lookupAppLocalizations(LocaleCubit.english);
    expect(read(data), ('Your order has arrived', 'Order 7 was delivered'));
    // An older entry, and one that is not as expected.
    expect(read({...data}..remove('en')), arabic);
    expect(
      read({
        ...data,
        'en': {'title': 'x'},
      }),
      arabic,
    );
  });

  test('notification documents and push data are read', () {
    final data = {
      'title': 'ع',
      'body': 'ن',
      'type': 'errand',
      'errandId': 'e1',
      'createdAt': Timestamp.now(),
      'readAt': null,
    };
    final unread = AppNotificationDto.fromMap('n', data)!;
    expect(unread.isRead, isFalse);
    expect(unread.target.type, NotificationType.errand);
    expect(unread.target.errandId, 'e1');
    expect(
      AppNotificationDto.fromMap('n', data, hasPendingWrites: true)!.isRead,
      isTrue,
    );
    expect(AppNotificationDto.fromMap('n', {'title': 'ع'}), isNull);
    expect(
      AppNotificationDto.targetFromMap({'type': 'driverReview'}).type,
      NotificationType.driverReview,
    );
    final available = AppNotificationDto.targetFromMap({
      'type': 'availableOrder',
      'orderId': 'o1',
    });
    expect(available.type, NotificationType.availableOrder);
    expect(available.orderId, 'o1');
    final unknown = AppNotificationDto.targetFromMap({
      'type': 'new',
      'orderId': '',
    });
    expect(unknown.type, NotificationType.general);
    expect(unknown.orderId, isNull);
  });
}
