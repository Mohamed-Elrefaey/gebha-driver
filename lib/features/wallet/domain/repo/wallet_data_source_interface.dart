import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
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

  /// How much may be owed, and where to pay it.
  Stream<WalletSettings> watchSettings();

  /// The driver's own requests, the newest first, up to [requestsLimit].
  Stream<List<WalletRequest>> watchRequests();

  /// What was earned from the day [from] to the day [to] in Cairo, both included.
  Future<Earnings> getEarnings({required DateTime from, required DateTime to});

  /// The path of a photo on the device, or null when the driver went back.
  Future<String?> takePhoto({required bool fromGallery});

  /// The photo Android took while it had closed the app, or null.
  Future<String?> takeLostPhoto();

  /// Uploads the proof of a payment. Returns its path in Storage.
  Future<String> uploadProof(
    String filePath, {
    void Function(double progress)? onProgress,
  });

  /// Tells the managers about a payment. A retry with the same form is safe.
  Future<DepositAnswer> requestDeposit(DepositForm form);
}
