import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';

/// Not one of Firebase's codes.
const String oldDebtCode = 'old-debt';

abstract interface class AuthDataSource {
  String? get phoneNumber;

  Future<bool> isRegistered(String phoneNumber);

  /// Throws a `FirebaseAuthException` when the password is wrong.
  Future<SignedIn> signInWithPassword({
    required String phoneNumber,
    required String password,
  });

  /// Throws a `FirebaseAuthException` when Firebase rejects the request.
  Future<PhoneVerification> sendCode(String phoneNumber, {int? resendToken});

  /// Throws a `FirebaseAuthException` when the code is wrong or expired.
  Future<SignedIn> verifyCode({
    required String verificationId,
    required String smsCode,
  });

  Future<void> completeProfile({
    required String name,
    required String password,
  });

  Future<void> resetPassword(String password);
}
