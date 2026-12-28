import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';

/// Every action is safe to repeat after a lost answer.
abstract interface class OrdersRepo {
  /// The oldest first, 50 at most.
  Stream<ResultApi<List<AvailableOrder>>> watchAvailable();

  /// Null when the order is not available any more.
  Stream<ResultApi<AvailableOrder?>> watchAvailableOrder(String orderId);

  /// The driver's open orders.
  Stream<ResultApi<List<DriverOrder>>> watchMine();
  Stream<ResultApi<DriverOrder>> watchOrder(String orderId);
  Stream<ResultApi<List<OrderItem>>> watchItems(String orderId);

  Future<ResultApi<void>> accept(String orderId);
  Future<ResultApi<void>> advance(String orderId, OrderStatus status);
  Future<ResultApi<BillStatus>> submitBill(String orderId, int itemsTotal);
  Future<ResultApi<void>> proposeItemChange(ItemProposal proposal);
  Future<ResultApi<void>> withdrawItemChange(String orderId, String changeId);
  Future<ResultApi<void>> confirmDelivery(String orderId, String code);
}
