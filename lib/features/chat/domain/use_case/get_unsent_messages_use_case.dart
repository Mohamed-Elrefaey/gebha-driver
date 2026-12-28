import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_repo_interface.dart';

@injectable
class GetUnsentMessagesUseCase {
  const GetUnsentMessagesUseCase(this._repo);

  final ChatRepo _repo;

  Future<List<UnsentMessage>> call(String orderId) => _repo.getUnsent(orderId);
}
