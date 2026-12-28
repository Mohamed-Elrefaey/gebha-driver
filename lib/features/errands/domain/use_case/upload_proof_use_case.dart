import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class UploadProofUseCase {
  const UploadProofUseCase(this._repo);

  final ErrandsRepo _repo;

  Future<ResultApi<String>> call(
    String errandId,
    String filePath, {
    void Function(double progress)? onProgress,
  }) => _repo.uploadProof(errandId, filePath, onProgress: onProgress);
}
