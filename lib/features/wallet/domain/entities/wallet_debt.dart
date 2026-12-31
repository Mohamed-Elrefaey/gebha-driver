import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';

/// What the managers chose for all wallets.
class WalletSettings {
  const WalletSettings({this.debtLimit = firstDebtLimit, this.payTo});

  /// The server's own limit until a manager saves another.
  static const int firstDebtLimit = 5000;

  /// What a driver may owe before new work stops, in piasters.
  final int debtLimit;

  /// Where to pay, in the managers' own words.
  final String? payTo;
}

/// What the driver owes now. The server decides the same way in
/// `driver_debt.ts` of the gebha repo.
class WalletDebt {
  WalletDebt(Wallet wallet, WalletSettings? settings)
    : owed = wallet.frozen - wallet.balance,
      limit = settings?.debtLimit,
      payTo = settings?.payTo;

  /// Zero or less when the driver owes nothing. What is frozen does not count.
  final int owed;

  /// Null when it could not be read.
  final int? limit;
  final String? payTo;

  /// Without a [limit] nobody is told that their work stopped: the server says so
  /// if it did.
  bool get stopsWork => switch (limit) {
    final limit? => owed >= limit,
    null => false,
  };
}
