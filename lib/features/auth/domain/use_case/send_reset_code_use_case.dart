import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';

/// Confirms by SMS that a user who forgot their password owns the number.
@injectable
class SendResetCodeUseCase {
  const SendResetCodeUseCase(this._authRepo);

  final AuthRepo _authRepo;

  /// [phoneNumber] must be in E.164 format.
  Future<ResultApi<PhoneVerification>> call(String phoneNumber) =>
      _authRepo.sendCode(phoneNumber);
}
