import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class FinishErrandUseCase {
  const FinishErrandUseCase(this._repo);

  final ErrandsRepo _repo;

  Future<ResultApi<bool>> call(
    String errandId, {
    required String photo,
    String? note,
  }) => _repo.finish(errandId, photo: photo, note: note);
}
