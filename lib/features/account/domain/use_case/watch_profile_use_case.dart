import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchProfileUseCase {
  const WatchProfileUseCase(this._accountRepo);

  final AccountRepo _accountRepo;

  Stream<ResultApi<DriverProfile>> call() => _accountRepo.watchProfile();
}
