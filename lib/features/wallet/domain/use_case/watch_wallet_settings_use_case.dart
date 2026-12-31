import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchWalletSettingsUseCase {
  const WatchWalletSettingsUseCase(this._repo);

  final WalletRepo _repo;

  Stream<ResultApi<WalletSettings>> call() => _repo.watchSettings();
}
