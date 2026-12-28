import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';

@injectable
class CompleteProfileUseCase {
  const CompleteProfileUseCase(this._authRepo);

  final AuthRepo _authRepo;

  /// The number the user has just confirmed.
  String? get phoneNumber => _authRepo.phoneNumber;

  Future<ResultApi<void>> call({
    required String name,
    required String password,
  }) => _authRepo.completeProfile(name: name.trim(), password: password);
}
