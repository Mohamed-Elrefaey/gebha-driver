import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';
import 'package:gebha_driver/features/support/domain/repo/support_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchSupportChatUseCase {
  const WatchSupportChatUseCase(this._repo);

  final SupportRepo _repo;

  Stream<ResultApi<SupportChat?>> call() => _repo.watchChat();
}
