import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';

abstract interface class WalletRepo {
  Stream<ResultApi<Wallet>> watchWallet();

  /// The entries since [from], the newest first, a page after [after].
  Stream<ResultApi<LivePage<LedgerEntry>>> watchLedger({
    DateTime? from,
    DateTime? after,
  });
}
