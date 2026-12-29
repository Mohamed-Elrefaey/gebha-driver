import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchFrozenUseCase {
  const WatchFrozenUseCase(this._repo);

  final WalletRepo _repo;

  Stream<ResultApi<List<LedgerEntry>>> call() => _repo.watchFrozen();
}
