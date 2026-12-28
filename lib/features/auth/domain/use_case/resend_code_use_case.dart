import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';

@injectable
class ResendCodeUseCase {
  const ResendCodeUseCase(this._authRepo);

  final AuthRepo _authRepo;

  Future<ResultApi<PhoneVerification>> call(CodeSent codeSent) => _authRepo
      .sendCode(codeSent.phoneNumber, resendToken: codeSent.resendToken);
}
