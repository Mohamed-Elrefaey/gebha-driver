import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SavePlateNumberUseCase {
  const SavePlateNumberUseCase(this._signupRepo);

  final SignupRepo _signupRepo;

  Future<ResultApi<void>> call(String plateNumber) =>
      _signupRepo.savePlateNumber(plateNumber);
}
