import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';

/// Reads the answer of `getMyEarnings`.
abstract final class EarningsDto {
  static Earnings fromMap(Map<String, dynamic> data) {
    int read(String key) => switch (data[key]) {
      final num value => value.toInt(),
      final value => throw FormatException('$key is not a number', value),
    };
    return Earnings(
      orders: read('orders'),
      errands: read('errands'),
      deliveryFees: read('deliveryFees'),
      errandsTotal: read('errandsTotal'),
      commission: read('commission'),
      bonuses: read('bonuses'),
      net: read('net'),
    );
  }
}
