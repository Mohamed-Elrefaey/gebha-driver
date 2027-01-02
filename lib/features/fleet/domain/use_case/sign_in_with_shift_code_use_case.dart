import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SignInWithShiftCodeUseCase {
  const SignInWithShiftCodeUseCase(this._repo);

  final ShiftCodeRepo _repo;

  Future<ResultApi<void>> call(String code) => _repo.signIn(code);
}
