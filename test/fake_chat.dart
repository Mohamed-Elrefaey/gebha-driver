import 'dart:async';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/features/chat/data/repo/chat_repo_imp.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_data_source_interface.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_outbox_interface.dart';
import 'package:gebha_driver/features/chat/domain/use_case/forget_unsent_messages_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/get_unsent_messages_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/mark_messages_read_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/send_message_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/watch_messages_use_case.dart';
import 'package:gebha_driver/features/chat/presentation/view_model/chat_cubit.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_use_case.dart';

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

ChatMessage chatMessage(
  String id,
  String text, {
  bool isMine = false,
  bool isRead = false,
  String? photo,
}) => ChatMessage(
  id: id,
  text: text,
  isMine: isMine,
  isRead: isRead,
  photo: photo,
  sentAt: DateTime(2026, 12, 28, 9, 2),
);

void registerChat(
  OrdersRepo orders,
  FakeChatDataSource chat,
  FakeChatOutbox outbox,
) {
  final repo = ChatRepoImpl(chat, outbox);
  serviceLocator.registerFactory(
    () => ChatCubit(
      WatchOrderUseCase(orders),
      WatchMessagesUseCase(repo),
      SendMessageUseCase(repo),
      GetUnsentMessagesUseCase(repo),
      ForgetUnsentMessagesUseCase(repo),
      MarkMessagesReadUseCase(repo),
    ),
  );
}
