import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';

@injectable
class VerifyCodeUseCase {
  const VerifyCodeUseCase(this._authRepo);

  final AuthRepo _authRepo;

  Future<ResultApi<PhoneVerification>> call({
    required String verificationId,
    required String smsCode,
  }) => _authRepo.verifyCode(verificationId: verificationId, smsCode: smsCode);
}
