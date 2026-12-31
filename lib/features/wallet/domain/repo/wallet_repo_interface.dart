import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';

/// How many frozen jobs are read. The rules allow 50 at most.
const int frozenLimit = 20;

/// How many requests are read. The rules allow 50 at most.
const int requestsLimit = 50;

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

  /// How much may be owed, and where to pay it.
  Stream<ResultApi<WalletSettings>> watchSettings();

  /// The driver's own requests, the newest first, up to [requestsLimit].
  Stream<ResultApi<List<WalletRequest>>> watchRequests();

  /// What was earned from the day [from] to the day [to] in Cairo, both included.
  Future<ResultApi<Earnings>> getEarnings({
    required DateTime from,
    required DateTime to,
  });

  /// The path of a photo on the device, or null when the driver went back.
  Future<ResultApi<String?>> takePhoto({required bool fromGallery});

  /// The photo Android took while it had closed the app, or null.
  Future<ResultApi<String?>> takeLostPhoto();

  /// Uploads the proof of a payment. Returns its path in Storage.
  Future<ResultApi<String>> uploadProof(
    String filePath, {
    void Function(double progress)? onProgress,
  });

  /// Tells the managers about a payment. A retry with the same form is safe.
  Future<ResultApi<DepositAnswer>> requestDeposit(DepositForm form);
}
