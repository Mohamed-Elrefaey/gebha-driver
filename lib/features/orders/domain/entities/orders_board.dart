import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';

/// The first tab: the driver's open orders, and the ones to accept.
class OrdersBoard {
  const OrdersBoard({required this.mine, required this.available});

  final List<DriverOrder> mine;

  /// The oldest first.
  final List<AvailableOrder> available;
}
