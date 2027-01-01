import 'package:gebha_driver/features/support/domain/repo/support_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class ForgetUnsentSupportUseCase {
  const ForgetUnsentSupportUseCase(this._repo);

  final SupportRepo _repo;

  Future<void> call(Set<String> ids) => _repo.forgetUnsent(ids);
}
