import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchSettledUseCase {
  const WatchSettledUseCase(this._repo);

  final WalletRepo _repo;

  Stream<ResultApi<LivePage<LedgerEntry>>> call(
    String settlementId, {
    DateTime? after,
  }) => _repo.watchSettled(settlementId, after: after);
}
