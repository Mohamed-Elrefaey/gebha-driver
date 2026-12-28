import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/chat/domain/repo/chat_repo_interface.dart';

@injectable
class ForgetUnsentMessagesUseCase {
  const ForgetUnsentMessagesUseCase(this._repo);

  final ChatRepo _repo;

  Future<void> call(String orderId, Set<String> ids) =>
      _repo.forgetUnsent(orderId, ids);
}
