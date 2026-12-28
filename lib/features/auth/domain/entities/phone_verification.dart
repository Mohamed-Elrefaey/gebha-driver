/// What the user needs to do after entering their number.
sealed class LoginStep {
  const LoginStep();
}

/// The number already has an account. The password screen gets this as its
/// route argument.
class PasswordRequired extends LoginStep {
  const PasswordRequired(this.phoneNumber);

  /// In E.164 format.
  final String phoneNumber;
}

/// The number is new, so it is being confirmed by SMS.
sealed class PhoneVerification extends LoginStep {
  const PhoneVerification();
}

/// An SMS is on its way. The verify screen gets this as its route argument.
class CodeSent extends PhoneVerification {
  const CodeSent({
    required this.phoneNumber,
    required this.verificationId,
    this.resendToken,
  });

  final String phoneNumber;
  final String verificationId;
  final int? resendToken;
}

/// The number is confirmed, by a code or by Android itself, and the user is
/// signed in.
class SignedIn extends PhoneVerification {
  const SignedIn({required this.isNewUser});

  /// True until the user completes their profile, even across sign-ins.
  final bool isNewUser;
}
