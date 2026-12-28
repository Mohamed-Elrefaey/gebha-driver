import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';

abstract interface class AuthRepo {
  /// The signed-in user's number in E.164 format.
  String? get phoneNumber;

  /// Whether [phoneNumber] finished signing up and has a password.
  Future<ResultApi<bool>> isRegistered(String phoneNumber);

  Future<ResultApi<SignedIn>> signInWithPassword({
    required String phoneNumber,
    required String password,
  });

  /// [phoneNumber] must be in E.164 format, such as `+201001234567`.
  /// Pass the [resendToken] of the last [CodeSent] to send the code again.
  Future<ResultApi<PhoneVerification>> sendCode(
    String phoneNumber, {
    int? resendToken,
  });

  Future<ResultApi<PhoneVerification>> verifyCode({
    required String verificationId,
    required String smsCode,
  });

  /// Saves the signed-in user's profile and the password for the next login.
  Future<ResultApi<void>> completeProfile({
    required String name,
    required String password,
  });

  /// Replaces the password of the user who has just confirmed their number.
  Future<ResultApi<void>> resetPassword(String password);
}
