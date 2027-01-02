import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SyncPlacesUseCase {
  const SyncPlacesUseCase(this._repo);

  final PlaceRepo _repo;

  Future<ResultApi<Duration?>> call() => _repo.sync();
}
