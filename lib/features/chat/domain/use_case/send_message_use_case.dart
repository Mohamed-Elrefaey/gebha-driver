import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_repo_interface.dart';

@injectable
class SendMessageUseCase {
  const SendMessageUseCase(this._repo);

  final ChatRepo _repo;

  Future<ResultApi<void>> call(String orderId, UnsentMessage message) =>
      _repo.sendMessage(orderId, message);
}
