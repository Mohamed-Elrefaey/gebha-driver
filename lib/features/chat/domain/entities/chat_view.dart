import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';

class ChatView {
  const ChatView({
    required this.orderNumber,
    required this.customerName,
    required this.isOpen,
    required this.messages,
    required this.unsent,
  });

  /// Null, like [customerName], in the chat with the support.
  final int? orderNumber;
  final String? customerName;

  /// False once the order is finished, so the chat can only be read.
  final bool isOpen;

  /// Oldest first.
  final List<ChatMessage> messages;

  /// Shown after [messages].
  final List<UnsentMessage> unsent;
}
