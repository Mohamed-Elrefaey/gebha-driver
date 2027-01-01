import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/support/domain/repo/support_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SendSupportMessageUseCase {
  const SendSupportMessageUseCase(this._repo);

  final SupportRepo _repo;

  Future<ResultApi<void>> call(UnsentMessage message) => _repo.send(message);
}
