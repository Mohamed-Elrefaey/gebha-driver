import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';

@injectable
class SignInWithPasswordUseCase {
  const SignInWithPasswordUseCase(this._authRepo);

  final AuthRepo _authRepo;

  Future<ResultApi<SignedIn>> call({
    required String phoneNumber,
    required String password,
  }) => _authRepo.signInWithPassword(
    phoneNumber: phoneNumber,
    password: password,
  );
}
