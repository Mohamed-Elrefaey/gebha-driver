import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';

/// Keeps the messages that did not reach the server, so they survive leaving
/// the chat and closing the app.
abstract interface class ChatOutbox {
  /// In the order they were written.
  Future<List<UnsentMessage>> read(String orderId);

  /// Does nothing for a message that is already kept.
  Future<void> add(String orderId, UnsentMessage message);

  Future<void> remove(String orderId, Set<String> ids);
}
