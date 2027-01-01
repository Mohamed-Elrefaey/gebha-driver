import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';

abstract interface class SupportDataSource {
  /// The chat that is not closed, or else the last one. Null when there was none.
  Stream<SupportChat?> watchChat();

  /// What both sides wrote after the first message, oldest first.
  Stream<List<ChatMessage>> watchMessages(String chatId);

  /// Goes in the chat that is not closed, or starts one.
  Future<void> send(UnsentMessage message);

  /// Marks what the inbox has about the chat.
  Future<void> markRead(String chatId);
}
