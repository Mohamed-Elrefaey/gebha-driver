import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_data_source_interface.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_outbox_interface.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_repo_interface.dart';

@LazySingleton(as: ChatRepo)
class ChatRepoImpl implements ChatRepo {
  const ChatRepoImpl(this._remoteDataSource, this._outbox);

  final ChatDataSource _remoteDataSource;
  final ChatOutbox _outbox;

  @override
  Stream<ResultApi<List<ChatMessage>>> watchMessages(String orderId) =>
      _remoteDataSource.watchMessages(orderId).toResults('watchMessages');

  /// The message is kept first and removed only after the server has it, so
  /// closing the app halfway does not lose it.
  @override
  Future<ResultApi<void>> sendMessage(String orderId, UnsentMessage message) =>
      guardCallable('sendMessage', () async {
        await _outbox.add(orderId, message);
        await _remoteDataSource.sendMessage(orderId, message);
        await _outbox.remove(orderId, {message.id});
      }, fallback: texts.errorSendMessage);

  @override
  Future<List<UnsentMessage>> getUnsent(String orderId) async => [
    for (final message in await _outbox.read(orderId))
      UnsentMessage(
        id: message.id,
        text: message.text,
        error: texts.messageNotSent,
      ),
  ];

  @override
  Future<void> forgetUnsent(String orderId, Set<String> ids) =>
      _outbox.remove(orderId, ids);

  @override
  Future<ResultApi<void>> markRead(String orderId, List<String> ids) =>
      guardApi(
        'markMessagesRead',
        () => _remoteDataSource.markRead(orderId, ids),
        timeout: serverTimeout,
      );
}
