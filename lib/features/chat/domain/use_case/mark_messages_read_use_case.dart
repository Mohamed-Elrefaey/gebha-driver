import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/chat/domain/repo/chat_repo_interface.dart';

@injectable
class MarkMessagesReadUseCase {
  const MarkMessagesReadUseCase(this._repo);

  final ChatRepo _repo;

  Future<ResultApi<void>> call(String orderId, List<String> ids) =>
      _repo.markRead(orderId, ids);
}
