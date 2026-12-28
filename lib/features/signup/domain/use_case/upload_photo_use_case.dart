import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class UploadPhotoUseCase {
  const UploadPhotoUseCase(this._signupRepo);

  final SignupRepo _signupRepo;

  Future<ResultApi<void>> call(
    DriverDocument document,
    String filePath, {
    required void Function(double progress) onProgress,
  }) => _signupRepo.uploadPhoto(document, filePath, onProgress: onProgress);
}
