/// The driver's account with the company, in piasters.
class Wallet {
  const Wallet({
    this.balance = 0,
    this.earned = 0,
    this.commission = 0,
    this.cash = 0,
    this.frozen = 0,
  });

  /// Positive: the company owes the driver. Negative: the driver holds money
  /// that is the company's.
  final int balance;

  /// Includes what the driver paid the shops, so it is not profit.
  final int earned;
  final int commission;
  final int cash;

  /// The part of [balance] that is frozen. Zero does not mean that no entry is.
  final int frozen;
}
