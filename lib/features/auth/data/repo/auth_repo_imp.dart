import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_data_source_interface.dart';

@LazySingleton(as: AuthRepo)
class AuthRepoImpl implements AuthRepo {
  const AuthRepoImpl(this._dataSource);

  final AuthDataSource _dataSource;

  @override
  String? get phoneNumber => _dataSource.phoneNumber;

  @override
  Future<ResultApi<bool>> isRegistered(String phoneNumber) => _guard(
    'isRegistered',
    () => _dataSource.isRegistered(phoneNumber),
    fallback: texts.errorTryAgain,
  );

  @override
  Future<ResultApi<SignedIn>> signInWithPassword({
    required String phoneNumber,
    required String password,
  }) => _guard(
    'signInWithPassword',
    () => _dataSource.signInWithPassword(
      phoneNumber: phoneNumber,
      password: password,
    ),
    fallback: texts.errorSignIn,
  );

  @override
  Future<ResultApi<PhoneVerification>> sendCode(
    String phoneNumber, {
    int? resendToken,
  }) => _guard(
    'sendCode',
    () => _dataSource.sendCode(phoneNumber, resendToken: resendToken),
    fallback: texts.errorSendCode,
  );

  @override
  Future<ResultApi<PhoneVerification>> verifyCode({
    required String verificationId,
    required String smsCode,
  }) => _guard(
    'verifyCode',
    () => _dataSource.verifyCode(
      verificationId: verificationId,
      smsCode: smsCode,
    ),
    fallback: texts.errorVerifyCode,
  );

  @override
  Future<ResultApi<void>> completeProfile({
    required String name,
    required String password,
  }) => _guard(
    'completeProfile',
    () => _dataSource.completeProfile(name: name, password: password),
    fallback: texts.errorSaveData,
  );

  @override
  Future<ResultApi<void>> resetPassword(String password) => _guard(
    'resetPassword',
    () => _dataSource.resetPassword(password),
    fallback: texts.errorChangePassword,
  );

  Future<ResultApi<T>> _guard<T>(
    String operation,
    Future<T> Function() action, {
    required String fallback,
  }) => guardApi(
    operation,
    action,
    fallback: fallback,
    messageForCode: _messageFor,
  );

  String? _messageFor(String code) => switch (code) {
    'invalid-phone-number' => texts.phoneInvalid,
    'invalid-verification-code' => texts.errorWrongSmsCode,
    'wrong-password' || 'invalid-credential' => texts.errorWrongPassword,
    'session-expired' || 'code-expired' => texts.errorCodeExpired,
    'too-many-requests' => texts.errorTooManyTries,
    'requires-recent-login' => texts.errorRecentLoginNeeded,
    oldDebtCode => texts.errorFeeOwed,
    'user-disabled' => texts.accountDisabled,
    _ => null,
  };
}
