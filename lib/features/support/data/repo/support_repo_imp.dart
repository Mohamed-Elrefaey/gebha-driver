import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_outbox_interface.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';
import 'package:gebha_driver/features/support/domain/repo/support_data_source_interface.dart';
import 'package:gebha_driver/features/support/domain/repo/support_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SupportRepo)
class SupportRepoImpl implements SupportRepo {
  const SupportRepoImpl(this._remoteDataSource, this._outbox);

  final SupportDataSource _remoteDataSource;
  final ChatOutbox _outbox;

  /// In the place of an order's id, which never looks like this.
  static const String _outboxKey = 'support';

  @override
  Stream<ResultApi<SupportChat?>> watchChat() =>
      _remoteDataSource.watchChat().toResults('watchSupportChat');

  @override
  Stream<ResultApi<List<ChatMessage>>> watchMessages(String chatId) =>
      _remoteDataSource.watchMessages(chatId).toResults('watchSupportMessages');

  /// Kept first and removed only after the server has it, like in the chat of an
  /// order.
  @override
  Future<ResultApi<void>> send(UnsentMessage message) =>
      guardCallable('startSupportChat', () async {
        await _outbox.add(_outboxKey, message);
        await _remoteDataSource.send(message);
        await _outbox.remove(_outboxKey, {message.id});
      }, fallback: texts.errorSendMessage);

  @override
  Future<List<UnsentMessage>> getUnsent() async => [
    for (final message in await _outbox.read(_outboxKey))
      UnsentMessage(
        id: message.id,
        text: message.text,
        error: texts.messageNotSent,
      ),
  ];

  @override
  Future<void> forgetUnsent(Set<String> ids) => _outbox.remove(_outboxKey, ids);

  @override
  Future<ResultApi<void>> markRead(String chatId) => guardApi(
    'markSupportRead',
    () => _remoteDataSource.markRead(chatId),
    timeout: serverTimeout,
  );
}
