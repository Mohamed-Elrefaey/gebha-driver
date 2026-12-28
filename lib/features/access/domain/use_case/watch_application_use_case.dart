import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/domain/repo/application_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchApplicationUseCase {
  const WatchApplicationUseCase(this._repo);

  final ApplicationRepo _repo;

  Stream<ResultApi<DriverApplication>> call() => _repo.watchApplication();
}
