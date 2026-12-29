import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';

/// How many frozen jobs are read. The rules allow 50 at most.
const int frozenLimit = 20;

abstract interface class WalletRepo {
  /// The frozen jobs, the newest first, up to [frozenLimit].
  Stream<ResultApi<List<LedgerEntry>>> watchFrozen();

  Stream<ResultApi<Wallet>> watchWallet();

  /// The entries since [from], the newest first, a page after [after].
  Stream<ResultApi<LivePage<LedgerEntry>>> watchLedger({
    DateTime? from,
    DateTime? after,
  });

  /// What a closed settlement paid, the oldest first, a page after [after].
  Stream<ResultApi<LivePage<LedgerEntry>>> watchSettled(
    String settlementId, {
    DateTime? after,
  });
}
