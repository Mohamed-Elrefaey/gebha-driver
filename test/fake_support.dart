import 'dart:async';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/support/data/repo/support_repo_imp.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';
import 'package:gebha_driver/features/support/domain/repo/support_data_source_interface.dart';
import 'package:gebha_driver/features/support/domain/use_case/forget_unsent_support_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/get_unsent_support_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/mark_support_read_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/send_support_message_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/watch_support_chat_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/watch_support_messages_use_case.dart';
import 'package:gebha_driver/features/support/presentation/view_model/support_chat_cubit.dart';

import 'fake_chat.dart';

/// Keeps the chats as the server does.
class FakeSupportDataSource implements SupportDataSource {
  final _changes = StreamController<void>.broadcast(sync: true);
  List<SupportChat> chats = [];
  Map<String, List<ChatMessage>> messages = {};

  /// The next sends fail while true.
  bool isOffline = false;

  /// Fails the next reads when not null.
  Exception? error;
  final List<(String, String)> sent = [];
  final List<String> read = [];

  void change(void Function() change) {
    change();
    _changes.add(null);
  }

  void answer(String chatId, ChatMessage message) =>
      change(() => messages[chatId] = [...?messages[chatId], message]);

  Stream<T> _live<T>(T Function() read) async* {
    if (error case final error?) throw error;
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<SupportChat?> watchChat() => _live(() => SupportChat.currentOf(chats));

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      _live(() => messages[chatId] ?? const []);

  @override
  Future<void> send(UnsentMessage message) async {
    sent.add((message.id, message.text));
    if (isOffline) throw TimeoutException('offline');
    final open = chats.where((chat) => !chat.isClosed).firstOrNull;
    if (open != null) {
      return answer(
        open.id,
        chatMessage(message.id, message.text, isMine: true),
      );
    }
    change(
      () => chats = [
        ...chats,
        supportChat(
          'chat ${message.id}',
          message.text,
          requestId: message.id,
          day: chats.length + 2,
        ),
      ],
    );
  }

  @override
  Future<void> markRead(String chatId) async => read.add(chatId);
}

SupportChat supportChat(
  String id,
  String text, {
  String? requestId,
  bool isClosed = false,
  int day = 1,
}) => SupportChat(
  id: id,
  requestId: requestId ?? 'request $id',
  text: text,
  isClosed: isClosed,
  createdAt: DateTime(2026, 12, day, 9),
);

void registerSupport(FakeSupportDataSource support, FakeChatOutbox outbox) {
  final repo = SupportRepoImpl(support, outbox);
  serviceLocator.registerFactory(
    () => SupportChatCubit(
      WatchSupportChatUseCase(repo),
      WatchSupportMessagesUseCase(repo),
      SendSupportMessageUseCase(repo),
      GetUnsentSupportUseCase(repo),
      ForgetUnsentSupportUseCase(repo),
      MarkSupportReadUseCase(repo),
    ),
  );
}
