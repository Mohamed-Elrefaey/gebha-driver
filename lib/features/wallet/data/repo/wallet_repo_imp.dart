import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_data_source_interface.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: WalletRepo)
class WalletRepoImpl implements WalletRepo {
  const WalletRepoImpl(this._dataSource);

  final WalletDataSource _dataSource;

  @override
  Stream<ResultApi<Wallet>> watchWallet() =>
      _dataSource.watchWallet().toResults('watchWallet');

  @override
  Stream<ResultApi<List<LedgerEntry>>> watchFrozen() =>
      _dataSource.watchFrozen().toResults('watchFrozen');

  @override
  Stream<ResultApi<LivePage<LedgerEntry>>> watchLedger({
    DateTime? from,
    DateTime? after,
  }) => _dataSource
      .watchLedger(from: from, after: after)
      .toResults('watchLedger');

  @override
  Stream<ResultApi<LivePage<LedgerEntry>>> watchSettled(
    String settlementId, {
    DateTime? after,
  }) => _dataSource
      .watchSettled(settlementId, after: after)
      .toResults('watchSettled');
}
