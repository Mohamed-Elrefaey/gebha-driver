import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';

abstract interface class OrdersDataSource {
  Stream<List<AvailableOrder>> watchAvailable();

  /// Null when the order is not available any more.
  Stream<AvailableOrder?> watchAvailableOrder(String orderId);
  Stream<List<DriverOrder>> watchMine();

  /// Null for an order this app version cannot read.
  Stream<DriverOrder?> watchOrder(String orderId);
  Stream<List<OrderItem>> watchItems(String orderId);

  Future<void> accept(String orderId);
  Future<void> advance(String orderId, OrderStatus status);
  Future<BillStatus> submitBill(String orderId, int itemsTotal);
  Future<void> proposeItemChange(ItemProposal proposal);
  Future<void> withdrawItemChange(String orderId, String changeId);
  Future<void> confirmDelivery(String orderId, String code);
}
