import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';

abstract interface class SupportRepo {
  /// The chat that is not closed, or else the last one. Null when there was none.
  Stream<ResultApi<SupportChat?>> watchChat();

  /// What both sides wrote after the first message, oldest first.
  Stream<ResultApi<List<ChatMessage>>> watchMessages(String chatId);

  /// Goes in the chat that is not closed, or starts one. Safe to repeat with the
  /// same message.
  Future<ResultApi<void>> send(UnsentMessage message);

  /// The messages that were written before and never sent.
  Future<List<UnsentMessage>> getUnsent();

  /// For messages that turned out to be on the server.
  Future<void> forgetUnsent(Set<String> ids);

  /// Marks what the inbox has about the chat.
  Future<ResultApi<void>> markRead(String chatId);
}
