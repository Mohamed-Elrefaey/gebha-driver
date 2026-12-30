import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';
import 'package:gebha_driver/features/app_update/domain/repo/app_update_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class DownloadAppUpdateUseCase {
  const DownloadAppUpdateUseCase(this._repo);

  final AppUpdateRepo _repo;

  Future<ResultApi<AppUpdate>> call() => _repo.download();
}
