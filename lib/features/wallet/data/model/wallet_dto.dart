import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';

/// Reads `wallets/{uid}`.
abstract final class WalletDto {
  /// A driver without a document has nothing yet. A value that is not a whole
  /// number throws, so that no wrong balance is shown.
  static Wallet fromMap(Map<String, dynamic>? data) {
    int amount(String key) => switch (data?[key]) {
      null => 0,
      final int value => value,
      final value => throw FormatException(
        'Wallet $key is not a number',
        value,
      ),
    };
    return Wallet(
      balance: amount(FirestoreFields.balance),
      earned: amount(FirestoreFields.earned),
      commission: amount(FirestoreFields.commission),
      cash: amount(FirestoreFields.cash),
      frozen: amount(FirestoreFields.frozen),
    );
  }
}
