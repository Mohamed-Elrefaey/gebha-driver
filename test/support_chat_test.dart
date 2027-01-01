import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/support_entry.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/notifications/data/model/app_notification_dto.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/support/data/model/support_chat_dto.dart';
import 'package:gebha_driver/features/support/presentation/view/screens/support_chat_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_chat.dart';
import 'fake_support.dart';
import 'fakes.dart';

void main() {
  late DriverHarness app;
  late FakeSupportDataSource support;

  setUp(() {
    app = DriverHarness();
    support = app.support;
  });
  tearDown(() async {
    AppToast.hide();
    await serviceLocator.reset();
  });

  Future<void> openChat(
    WidgetTester tester, {
    ThemeMode theme = ThemeMode.light,
    Locale language = LocaleCubit.arabic,
  }) async {
    await app.open(
      tester,
      access: AccountAccess.driver,
      theme: theme,
      language: language,
    );
    app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.supportChat);
    await tester.pumpAndSettle();
    expect(find.byType(SupportChatScreen), findsOneWidget);
  }

  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byTooltip('ابعت'));
    await tester.pumpAndSettle();
  }

  testWidgets('the account opens an empty chat, and a message starts it', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    await tapText(tester, 'حسابي');
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SupportChatEntry));
    await tester.pumpAndSettle();
    expect(find.text('أهلًا بيك! نقدر نساعدك في إيه؟'), findsOneWidget);
    // Those are about an order's customer.
    expect(find.text('وصلك الكود؟'), findsNothing);
    expect(support.read, isEmpty);

    await write(tester, 'عندي سؤال');
    expect(support.sent.single.$2, 'عندي سؤال');
    expect(find.text('عندي سؤال'), findsOneWidget);
    expect(find.text('أهلًا بيك! نقدر نساعدك في إيه؟'), findsNothing);
    expect(app.chatOutbox.kept, isEmpty);

    await write(tester, 'عن المحفظة');
    expect(support.chats, hasLength(1));
    expect(find.text('عن المحفظة'), findsOneWidget);
  });

  testWidgets('answers arrive live and are marked as read', (tester) async {
    support.chats = [supportChat('a', 'عندي سؤال')];
    await openChat(tester);
    expect(support.read, ['a']);
    support.answer('a', chatMessage('m', 'اتفضل'));
    await tester.pumpAndSettle();
    expect(find.text('اتفضل'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('فريق جبها')), findsWidgets);
    expect(support.read, ['a', 'a']);
  });

  testWidgets('a failed message is kept and retried with the same id', (
    tester,
  ) async {
    support.isOffline = true;
    await openChat(tester);
    await write(tester, 'تمام');
    expect(find.text('جرّب تاني'), findsOneWidget);
    expect(app.chatOutbox.kept, hasLength(1));

    // It is still there after leaving the chat.
    app.navigation.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.supportChat);
    await tester.pumpAndSettle();
    expect(find.text('تمام'), findsOneWidget);

    support.isOffline = false;
    await tapText(tester, 'جرّب تاني');
    expect(support.sent, hasLength(2));
    expect(support.sent.toSet(), hasLength(1));
    expect(find.text('جرّب تاني'), findsNothing);
    expect(find.text('تمام'), findsOneWidget);
    expect(app.chatOutbox.kept, isEmpty);
  });

  testWidgets('a closed chat is only read, and a new one starts from it', (
    tester,
  ) async {
    support.chats = [supportChat('a', 'القديمة')];
    await openChat(tester);
    support.change(
      () => support.chats = [supportChat('a', 'القديمة', isClosed: true)],
    );
    await tester.pumpAndSettle();
    expect(find.text('القديمة'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tapText(tester, 'ابدأ محادثة جديدة');
    expect(find.text('القديمة'), findsNothing);
    expect(find.text('أهلًا بيك! نقدر نساعدك في إيه؟'), findsOneWidget);
    // News about the old chat does not bring it back.
    support.change(() {});
    await tester.pumpAndSettle();
    expect(find.text('القديمة'), findsNothing);

    await write(tester, 'الجديدة');
    expect(support.chats, hasLength(2));
    expect(find.text('الجديدة'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('a chat that cannot be read can be tried again', (tester) async {
    support.error = Exception('no');
    await openChat(tester);
    expect(find.byType(TextField), findsNothing);
    support.error = null;
    await tapText(tester, 'جرّب تاني');
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('an answer opens the chat, and shows no banner over it', (
    tester,
  ) async {
    final target = AppNotificationDto.targetFromMap(const {
      'type': 'general',
      'kind': 'support',
      'complaintId': 'a',
    });
    support.chats = [supportChat('a', 'عندي سؤال')];
    await app.open(tester, access: AccountAccess.driver);
    app.push.tap(target);
    await tester.pumpAndSettle();
    expect(find.byType(SupportChatScreen), findsOneWidget);

    app.push.received.add(
      PushMessage(title: 'الدعم', body: 'رد جديد', target: target),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppToastCard), findsNothing);
  });

  test('an answer to a complaint about an order is not a support chat', () {
    final target = AppNotificationDto.targetFromMap(const {
      'type': 'general',
      'complaintId': 'a',
    });
    expect(target.type, NotificationType.general);
    expect(target.supportChatId, isNull);
  });

  test('a chat is read, and skipped without its time', () {
    final data = {
      'requestId': 'r',
      'description': 'سؤال',
      'status': 'closed',
      'createdAt': Timestamp.fromMillisecondsSinceEpoch(0),
    };
    expect(SupportChatDto.fromMap('a', data)?.isClosed, isTrue);
    expect(
      SupportChatDto.fromMap('a', {...data, 'status': 'open'})?.isClosed,
      isFalse,
    );
    expect(SupportChatDto.fromMap('a', {...data}..remove('createdAt')), isNull);
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('the chat fits a small screen, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> check(String state) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: state);
        await expectLater(
          tester,
          meetsGuideline(iOSTapTargetGuideline),
          reason: state,
        );
      }

      await openChat(tester, theme: theme, language: language);
      await check('empty');
      app.chatOutbox.kept.add(UnsentMessage(id: 'u', text: 'لسه ' * 30));
      support.change(() => support.chats = [supportChat('a', 'سؤال ' * 40)]);
      support.answer('a', chatMessage('m', 'رد طويل ' * 30));
      await check('open');
      support.change(
        () => support.chats = [supportChat('a', 'سؤال ' * 40, isClosed: true)],
      );
      await check('closed');
    });
  }
}
