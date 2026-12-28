import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SubmitApplicationUseCase {
  const SubmitApplicationUseCase(this._signupRepo);

  final SignupRepo _signupRepo;

  Future<ResultApi<Set<ApplicationItem>>> call() => _signupRepo.submit();
}
