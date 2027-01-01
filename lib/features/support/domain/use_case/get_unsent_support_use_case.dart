import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/support/domain/repo/support_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetUnsentSupportUseCase {
  const GetUnsentSupportUseCase(this._repo);

  final SupportRepo _repo;

  Future<List<UnsentMessage>> call() => _repo.getUnsent();
}
