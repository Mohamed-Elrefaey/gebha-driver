import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/chat/data/model/chat_message_dto.dart';
import 'package:gebha_driver/features/chat/data/repo/chat_outbox_imp.dart';
import 'package:gebha_driver/features/chat/data/repo/chat_repo_imp.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_data_source_interface.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_outbox_interface.dart';
import 'package:gebha_driver/features/chat/domain/use_case/forget_unsent_messages_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/get_unsent_messages_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/mark_messages_read_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/send_message_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/watch_messages_use_case.dart';
import 'package:gebha_driver/features/chat/presentation/view/screens/chat_screen.dart';
import 'package:gebha_driver/features/chat/presentation/view_model/chat_cubit.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_use_case.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';
import 'orders_test.dart' show accepted;

class FakeChatDataSource implements ChatDataSource {
  final _changes = StreamController<void>.broadcast(sync: true);
  List<ChatMessage> messages = [];

  /// The next sends fail while true.
  bool isOffline = false;
  final List<(String, String, String)> sent = [];
  final List<List<String>> read = [];

  void arrive(ChatMessage message) {
    messages = [...messages, message];
    _changes.add(null);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String orderId) async* {
    yield messages;
    yield* _changes.stream.map((_) => messages);
  }

  @override
  Future<void> sendMessage(String orderId, UnsentMessage message) async {
    sent.add((orderId, message.id, message.text));
    if (isOffline) throw TimeoutException('offline');
    arrive(chatMessage(message.id, message.text, isMine: true));
  }

  @override
  Future<void> markRead(String orderId, List<String> ids) async =>
      read.add(ids);
}

class FakeChatOutbox implements ChatOutbox {
  final List<UnsentMessage> kept = [];

  @override
  Future<List<UnsentMessage>> read(String orderId) async => [...kept];

  @override
  Future<void> add(String orderId, UnsentMessage message) async {
    if (kept.every((saved) => saved.id != message.id)) kept.add(message);
  }

  @override
  Future<void> remove(String orderId, Set<String> ids) async =>
      kept.removeWhere((message) => ids.contains(message.id));
}

class _NoUser extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

ChatMessage chatMessage(
  String id,
  String text, {
  bool isMine = false,
  bool isRead = false,
}) => ChatMessage(
  id: id,
  text: text,
  isMine: isMine,
  isRead: isRead,
  sentAt: DateTime(2026, 12, 28, 9, 2),
);

void main() {
  late DriverHarness app;
  late FakeChatDataSource chat;
  late FakeChatOutbox outbox;

  setUp(() {
    app = DriverHarness();
    chat = FakeChatDataSource();
    outbox = FakeChatOutbox();
    final repo = ChatRepoImpl(chat, outbox);
    serviceLocator.registerFactory(
      () => ChatCubit(
        WatchOrderUseCase(app.orders),
        WatchMessagesUseCase(repo),
        SendMessageUseCase(repo),
        GetUnsentMessagesUseCase(repo),
        ForgetUnsentMessagesUseCase(repo),
        MarkMessagesReadUseCase(repo),
      ),
    );
  });
  tearDown(() async {
    AppToast.hide();
    await serviceLocator.reset();
  });

  Future<void> openChat(
    WidgetTester tester, {
    OrderStatus status = OrderStatus.accepted,
    ThemeMode theme = ThemeMode.light,
  }) async {
    app.orders.mine = {'1': accepted(status: status)};
    await app.open(tester, access: AccountAccess.driver, theme: theme);
    app.navigation.navigatorKey.currentState!.pushNamed(
      AppRoutes.order,
      arguments: '1',
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'محادثة العميل');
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

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the chat fits a small screen, ${theme.name}', (tester) async {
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
      await openChat(tester, theme: theme);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    });
  }
}
