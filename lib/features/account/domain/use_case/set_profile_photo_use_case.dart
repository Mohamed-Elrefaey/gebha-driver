import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SetProfilePhotoUseCase {
  const SetProfilePhotoUseCase(this._accountRepo);

  final AccountRepo _accountRepo;

  Future<ResultApi<void>> call(String filePath) =>
      _accountRepo.setPhoto(filePath);
}
