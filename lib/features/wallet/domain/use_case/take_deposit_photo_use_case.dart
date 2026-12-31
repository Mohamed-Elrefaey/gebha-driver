import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class TakeDepositPhotoUseCase {
  const TakeDepositPhotoUseCase(this._repo);

  final WalletRepo _repo;

  Future<ResultApi<String?>> call({required bool fromGallery}) =>
      _repo.takePhoto(fromGallery: fromGallery);
}
