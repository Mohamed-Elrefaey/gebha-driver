import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';

abstract interface class WalletDataSource {
  Stream<Wallet> watchWallet();

  /// The entries since [from], the newest first, a page after [after].
  Stream<LivePage<LedgerEntry>> watchLedger({DateTime? from, DateTime? after});
}
