enum LedgerType {
  order,
  errand,

  /// The money that was moved between the driver and the company for a week.
  settlement,
}

/// One change of the wallet, or one frozen job, in piasters.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.sourceId,
    required this.amount,
    required this.createdAt,
    this.earned = 0,
    this.commission = 0,
    this.cash = 0,
    this.orderNumber,
    this.title,
    this.weekStart,
    this.paymentReference,
    this.frozenReason,
    this.frozenAt,
  });

  final String id;
  final LedgerType type;

  /// The id of the order, the errand or the settlement.
  final String sourceId;

  /// The change of the balance. Of a job it is [earned] - [commission] -
  /// [cash], and of a settlement the money that was moved: positive when the
  /// driver paid the company. A settlement has none of the other three.
  final int amount;
  final int earned;
  final int commission;
  final int cash;
  final DateTime createdAt;

  /// Of an order.
  final int? orderNumber;

  /// Of an errand.
  final String? title;

  /// Of a settlement: the Saturday its week started, and the reference of the
  /// payment, which a week with nothing to pay has none of.
  final DateTime? weekStart;
  final String? paymentReference;

  /// Of a frozen job: what the admin wrote, and when.
  final String? frozenReason;
  final DateTime? frozenAt;
}
