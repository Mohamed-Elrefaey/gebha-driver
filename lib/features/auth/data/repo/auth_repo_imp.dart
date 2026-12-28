import 'package:injectable/injectable.dart';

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
    fallback: 'حصلت مشكلة، جرّب تاني',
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
    fallback: 'مقدرناش ندخّلك، جرّب تاني',
  );

  @override
  Future<ResultApi<PhoneVerification>> sendCode(
    String phoneNumber, {
    int? resendToken,
  }) => _guard(
    'sendCode',
    () => _dataSource.sendCode(phoneNumber, resendToken: resendToken),
    fallback: 'مقدرناش نبعت الكود، جرّب تاني',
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
    fallback: 'مقدرناش نأكد الكود، جرّب تاني',
  );

  @override
  Future<ResultApi<void>> completeProfile({
    required String name,
    required String password,
  }) => _guard(
    'completeProfile',
    () => _dataSource.completeProfile(name: name, password: password),
    fallback: 'مقدرناش نحفظ بياناتك، جرّب تاني',
  );

  @override
  Future<ResultApi<void>> resetPassword(String password) => _guard(
    'resetPassword',
    () => _dataSource.resetPassword(password),
    fallback: 'مقدرناش نغيّر الباسورد، جرّب تاني',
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
    'invalid-phone-number' => 'رقم الموبايل مش صحيح',
    'invalid-verification-code' => 'الكود مش صحيح، راجعه وجرّب تاني',
    'wrong-password' || 'invalid-credential' => 'الباسورد مش صحيح، جرّب تاني',
    'session-expired' || 'code-expired' => 'الكود انتهى، اطلب كود جديد',
    'too-many-requests' => 'حاولت كتير، استنى شوية وجرّب تاني',
    'requires-recent-login' => 'عدّى وقت كتير، ارجع واطلب كود جديد',
    'user-disabled' => 'الحساب ده موقوف',
    _ => null,
  };
}
