import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class UploadDepositPhotoUseCase {
  const UploadDepositPhotoUseCase(this._repo);

  final WalletRepo _repo;

  Future<ResultApi<String>> call(
    String filePath, {
    void Function(double progress)? onProgress,
  }) => _repo.uploadProof(filePath, onProgress: onProgress);
}
