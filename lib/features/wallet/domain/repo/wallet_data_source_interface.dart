import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';

abstract interface class WalletDataSource {
  /// The frozen jobs, the newest first, up to [frozenLimit].
  Stream<List<LedgerEntry>> watchFrozen();

  Stream<Wallet> watchWallet();

  /// The entries since [from], the newest first, a page after [after].
  Stream<LivePage<LedgerEntry>> watchLedger({DateTime? from, DateTime? after});

  /// What a closed settlement paid, the oldest first, a page after [after].
  Stream<LivePage<LedgerEntry>> watchSettled(
    String settlementId, {
    DateTime? after,
  });
}
