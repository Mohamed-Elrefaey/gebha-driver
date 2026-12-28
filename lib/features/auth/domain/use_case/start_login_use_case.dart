import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';

import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';

/// Asks for the password if the number has an account, else sends a code.
@injectable
class StartLoginUseCase {
  const StartLoginUseCase(this._authRepo);

  final AuthRepo _authRepo;

  /// Takes the number as the user typed it.
  Future<ResultApi<LoginStep>> call(String phone) async {
    final phoneNumber = EgyptianPhone.toE164(phone);
    if (phoneNumber == null) {
      return const AppError(EgyptianPhone.invalidMessage);
    }
    return switch (await _authRepo.isRegistered(phoneNumber)) {
      Success(data: true) => Success(PasswordRequired(phoneNumber)),
      Success(data: false) => await _authRepo.sendCode(phoneNumber),
      AppError(:final messageError) => AppError(messageError),
    };
  }
}
