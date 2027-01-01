import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/support/domain/repo/support_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class MarkSupportReadUseCase {
  const MarkSupportReadUseCase(this._repo);

  final SupportRepo _repo;

  Future<ResultApi<void>> call(String chatId) => _repo.markRead(chatId);
}
