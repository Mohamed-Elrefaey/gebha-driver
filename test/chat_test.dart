import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/full_screen_photo.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/chat/data/model/chat_message_dto.dart';
import 'package:gebha_driver/features/chat/data/repo/chat_outbox_imp.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/presentation/view/screens/chat_screen.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_chat.dart';
import 'fakes.dart';
import 'orders_test.dart' show accepted;

class _NoUser extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

void main() {
  late DriverHarness app;
  late FakeChatDataSource chat;
  late FakeChatOutbox outbox;

  setUp(() {
    app = DriverHarness();
    chat = app.chat;
    outbox = app.chatOutbox;
  });
  tearDown(() async {
    AppToast.hide();
    await serviceLocator.reset();
  });

  Future<void> openChat(
    WidgetTester tester, {
    OrderStatus status = OrderStatus.accepted,
    ThemeMode theme = ThemeMode.light,
    Locale language = LocaleCubit.arabic,
  }) async {
    app.orders.mine = {'1': accepted(status: status)};
    await app.open(
      tester,
      access: AccountAccess.driver,
      theme: theme,
      language: language,
    );
    app.navigation.navigatorKey.currentState!.pushNamed(
      AppRoutes.order,
      arguments: '1',
    );
    await tester.pumpAndSettle();
    await tapText(tester, texts.customerChat);
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.byType(Skeleton), findsNothing);
  }

  testWidgets('messages arrive live and are marked as read', (tester) async {
    chat.messages = [chatMessage('a', 'أنا عند البوابة')];
    await openChat(tester);
    expect(find.text('أنا عند البوابة'), findsOneWidget);
    expect(chat.read, [
      ['a'],
    ]);

    chat.arrive(chatMessage('b', 'مستنيك'));
    await tester.pumpAndSettle();
    expect(find.text('مستنيك'), findsOneWidget);
    expect(chat.read.last, ['b']);
  });

  testWidgets('a message is sent, and the quick question too', (tester) async {
    await openChat(tester);
    await tester.enterText(find.byType(TextField), ' جاي أنزل ');
    await tester.pump();
    await tester.tap(find.byTooltip('ابعت'));
    await tester.pumpAndSettle();
    expect(chat.sent.single.$3, 'جاي أنزل');
    expect(find.text('جاي أنزل'), findsOneWidget);
    expect(find.byIcon(Icons.done), findsOneWidget);
    expect(outbox.kept, isEmpty);

    await tapText(tester, 'وصلك الكود؟');
    expect(chat.sent.last.$3, 'وصلك الكود؟');
  });

  testWidgets('a failed message is kept and retried with the same id', (
    tester,
  ) async {
    chat.isOffline = true;
    await openChat(tester);
    await tester.enterText(find.byType(TextField), 'تمام');
    await tester.pump();
    await tester.tap(find.byTooltip('ابعت'));
    await tester.pumpAndSettle();
    expect(find.text('جرّب تاني'), findsOneWidget);
    expect(outbox.kept, hasLength(1));

    // It is still there after leaving the chat.
    app.navigation.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    await tapText(tester, 'محادثة العميل');
    expect(find.text('تمام'), findsOneWidget);

    chat.isOffline = false;
    await tapText(tester, 'جرّب تاني');
    expect(chat.sent.map((sent) => sent.$2).toSet(), hasLength(1));
    expect(find.text('جرّب تاني'), findsNothing);
    expect(outbox.kept, isEmpty);
  });

  testWidgets('a finished order can only be read', (tester) async {
    chat.messages = [chatMessage('a', 'شكرا')];
    outbox.kept.add(const UnsentMessage(id: 'u', text: 'لسه'));
    await openChat(tester);
    app.orders.change(
      () => app.orders.mine = {'1': accepted(status: OrderStatus.delivered)},
    );
    await tester.pumpAndSettle();
    expect(find.text('شكرا'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('جرّب تاني'), findsNothing);
    expect(find.text('الطلب خلص، فالمحادثة بقت للقراءة بس'), findsOneWidget);
  });

  testWidgets('a photo without words loads, and opens full screen', (
    tester,
  ) async {
    const path = 'orders/1/chat/p1.jpg';
    app.photos.error = 'فشل';
    chat.messages = [chatMessage('a', '', photo: path)];
    await openChat(tester);
    expect(find.text('فشل'), findsOneWidget);

    app.photos.error = null;
    await tapText(tester, 'جرّب تاني');
    expect(app.photos.loaded, [path, path]);
    await tester.tap(find.bySemanticsLabel('كبّر صورة من المحادثة'));
    await tester.pumpAndSettle();
    expect(find.byType(FullScreenPhoto), findsOneWidget);
  });

  test('a message is read with and without a photo', () {
    final data = {
      'senderId': 'c',
      'text': '',
      'createdAt': Timestamp.fromMillisecondsSinceEpoch(0),
    };
    ChatMessage? read(Map<String, dynamic> data) =>
        ChatMessageDto.fromMap('a', data, userId: 'd');
    expect(read(data)?.photo, isNull);
    expect(read({...data, 'photo': 'p.jpg'})?.photo, 'p.jpg');
  });

  test('the device keeps unsent messages', () async {
    SharedPreferences.setMockInitialValues({});
    final device = DeviceChatOutbox(_NoUser());
    const message = UnsentMessage(id: 'a', text: 'تمام');
    await device.add('1', message);
    await device.add('1', message);
    expect((await device.read('1')).map((saved) => saved.text), ['تمام']);
    await device.remove('1', {'a'});
    expect(await device.read('1'), isEmpty);
  });

  test('a message without its time is skipped', () {
    expect(
      ChatMessageDto.fromMap('a', {'senderId': 'd', 'text': 'x'}, userId: 'd'),
      isNull,
    );
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('the chat fits a small screen, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      chat
        ..isOffline = true
        ..messages = [
          chatMessage('a', 'رسالة طويلة ' * 30),
          chatMessage('b', 'تمام ' * 30, isMine: true, isRead: true),
        ];
      outbox.kept.add(UnsentMessage(id: 'u', text: 'لسه ' * 30));
      await openChat(tester, theme: theme, language: language);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    });
  }
}
