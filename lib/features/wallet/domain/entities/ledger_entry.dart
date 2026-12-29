enum LedgerType { order, errand }

/// What one finished order or errand did to the wallet, in piasters.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.sourceId,
    required this.amount,
    required this.earned,
    required this.commission,
    required this.cash,
    required this.createdAt,
    this.orderNumber,
    this.title,
  });

  final String id;
  final LedgerType type;

  /// The id of the order or the errand.
  final String sourceId;

  /// The change of the balance: [earned] - [commission] - [cash].
  final int amount;
  final int earned;
  final int commission;
  final int cash;
  final DateTime createdAt;

  /// Of an order.
  final int? orderNumber;

  /// Of an errand.
  final String? title;
}
