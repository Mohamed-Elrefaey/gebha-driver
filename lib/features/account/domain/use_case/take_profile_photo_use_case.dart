import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class TakeProfilePhotoUseCase {
  const TakeProfilePhotoUseCase(this._accountRepo);

  final AccountRepo _accountRepo;

  Future<ResultApi<String?>> call({required bool fromGallery}) =>
      _accountRepo.takePhoto(fromGallery: fromGallery);
}
