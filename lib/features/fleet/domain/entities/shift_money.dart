/// How near the cash that the driver holds is to the limit.
enum CashState { ok, near, full }

/// What the server added up for the shift. The app only shows it. Money is in
/// piasters.
class ShiftMoney {
  const ShiftMoney({
    required this.openingFloat,
    required this.cashFares,
    required this.walletFares,
    required this.cashFees,
    required this.cashDiscounts,
    required this.goodsCollected,
    required this.goodsPaid,
    required this.fuel,
    required this.otherExpenses,
    required this.deposited,
    required this.expectedCash,
    required this.driverShare,
    required this.settlement,
    this.cashLimit,
    this.cashState = CashState.ok,
    this.pendingExpenses = 0,
    this.pendingDeposits = 0,
    this.isConfirmed = false,
  });

  final int openingFloat;
  final int cashFares;
  final int walletFares;
  final int cashFees;
  final int cashDiscounts;
  final int goodsCollected;
  final int goodsPaid;
  final int fuel;
  final int otherExpenses;
  final int deposited;

  /// What the driver should be holding now.
  final int expectedCash;
  final int driverShare;

  /// Above zero the driver pays Gebha, below zero Gebha pays the driver.
  final int settlement;
  final int? cashLimit;
  final CashState cashState;
  final int pendingExpenses;
  final int pendingDeposits;
  final bool isConfirmed;
}
