import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';

/// Reads `settings/wallet`. It does not exist until a manager saves it.
abstract final class WalletSettingsDto {
  static WalletSettings fromMap(Map<String, dynamic>? data) {
    final limit = data?[FirestoreFields.debtLimit];
    final payTo = data?[FirestoreFields.payTo];
    return WalletSettings(
      debtLimit: limit is num ? limit.toInt() : WalletSettings.firstDebtLimit,
      payTo: payTo is String && payTo.trim().isNotEmpty ? payTo.trim() : null,
    );
  }
}
