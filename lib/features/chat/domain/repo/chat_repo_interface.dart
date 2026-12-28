import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';

abstract interface class ChatRepo {
  /// The newest messages of the order, oldest first and kept up to date.
  Stream<ResultApi<List<ChatMessage>>> watchMessages(String orderId);

  /// Safe to repeat with the same message.
  Future<ResultApi<void>> sendMessage(String orderId, UnsentMessage message);

  /// The messages that were written before and never sent.
  Future<List<UnsentMessage>> getUnsent(String orderId);

  /// For messages that turned out to be on the server.
  Future<void> forgetUnsent(String orderId, Set<String> ids);

  Future<ResultApi<void>> markRead(String orderId, List<String> ids);
}
