/// What the driver earned in a period, in piasters.
class Earnings {
  const Earnings({
    this.orders = 0,
    this.errands = 0,
    this.deliveryFees = 0,
    this.errandsTotal = 0,
    this.commission = 0,
    this.bonuses = 0,
    this.net = 0,
  });

  /// How many jobs were finished.
  final int orders;
  final int errands;

  /// Without what the driver paid the shops.
  final int deliveryFees;
  final int errandsTotal;
  final int commission;
  final int bonuses;

  /// [deliveryFees] + [errandsTotal] + [bonuses] - [commission].
  final int net;
}
