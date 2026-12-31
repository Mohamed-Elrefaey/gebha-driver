import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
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

  @override
  Stream<ResultApi<WalletSettings>> watchSettings() =>
      _dataSource.watchSettings().toResults('watchWalletSettings');

  /// The rules may not know the requests yet, so a refusal must not tell the
  /// driver to sign in again.
  @override
  Stream<ResultApi<List<WalletRequest>>> watchRequests() => _dataSource
      .watchRequests()
      .toResults('watchWalletRequests')
      .map(
        (result) =>
            result is AppError<List<WalletRequest>> &&
                result.type == AppErrorType.unauthorized
            ? AppError(texts.errorLoadDeposits, type: result.type)
            : result,
      );

  @override
  Future<ResultApi<Earnings>> getEarnings({
    required DateTime from,
    required DateTime to,
  }) => guardCallable(
    'getMyEarnings',
    () => _dataSource.getEarnings(from: from, to: to),
    fallback: texts.errorLoadData,
  );

  @override
  Future<ResultApi<String?>> takePhoto({required bool fromGallery}) => _photo(
    'takeDepositPhoto',
    () => _dataSource.takePhoto(fromGallery: fromGallery),
    fromGallery ? texts.errorOpenGallery : texts.errorOpenCamera,
  );

  @override
  Future<ResultApi<String?>> takeLostPhoto() => _photo(
    'takeLostDepositPhoto',
    _dataSource.takeLostPhoto,
    texts.errorOpenCamera,
  );

  /// The camera's errors are not network errors, so they get their own words.
  Future<ResultApi<String?>> _photo(
    String operation,
    Future<String?> Function() action,
    String message,
  ) async {
    final result = await guardApi(operation, action);
    return result is AppError<String?> ? AppError(message) : result;
  }

  @override
  Future<ResultApi<String>> uploadProof(
    String filePath, {
    void Function(double progress)? onProgress,
  }) => guardApi(
    'uploadDepositProof',
    () => _dataSource.uploadProof(filePath, onProgress: onProgress),
    fallback: texts.errorUploadPhoto,
  );

  @override
  Future<ResultApi<DepositAnswer>> requestDeposit(DepositForm form) =>
      guardCallable(
        'requestMyDeposit',
        () => _dataSource.requestDeposit(form),
        fallback: texts.errorSendDeposit,
      );
}
