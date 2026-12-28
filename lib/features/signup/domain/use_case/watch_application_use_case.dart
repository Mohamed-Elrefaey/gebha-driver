import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchApplicationUseCase {
  const WatchApplicationUseCase(this._signupRepo);

  final SignupRepo _signupRepo;

  Stream<ResultApi<DriverApplication>> call() => _signupRepo.watchApplication();
}
