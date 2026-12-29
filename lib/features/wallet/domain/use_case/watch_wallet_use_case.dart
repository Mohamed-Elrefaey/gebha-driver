import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchWalletUseCase {
  const WatchWalletUseCase(this._repo);

  final WalletRepo _repo;

  Stream<ResultApi<Wallet>> call() => _repo.watchWallet();
}
