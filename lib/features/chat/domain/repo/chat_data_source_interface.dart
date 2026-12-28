import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';

abstract interface class ChatDataSource {
  /// The newest [maxChatMessages], oldest first.
  Stream<List<ChatMessage>> watchMessages(String orderId);

  Future<void> sendMessage(String orderId, UnsentMessage message);

  Future<void> markRead(String orderId, List<String> ids);
}

/// The most messages the rules allow in one read.
const int maxChatMessages = 100;
