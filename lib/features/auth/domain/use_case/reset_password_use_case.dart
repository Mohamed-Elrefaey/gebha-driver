import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';

@injectable
class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._authRepo);

  final AuthRepo _authRepo;

  Future<ResultApi<void>> call(String password) =>
      _authRepo.resetPassword(password);
}
