import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/code_check.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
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

  Future<ResultApi<void>> accept(
    String orderId, {
    required DateTime? seenEditedAt,
  });
  Future<ResultApi<void>> advance(String orderId, OrderStatus status);

  /// [photo] is the Storage path of the bill's photo.
  Future<ResultApi<BillStatus>> submitBill(
    String orderId,
    int itemsTotal,
    String photo, {
    int? shopIndex,
  });
  Future<ResultApi<void>> proposeItemChange(ItemProposal proposal);
  Future<ResultApi<void>> withdrawItemChange(String orderId, String changeId);
  Future<ResultApi<CodeCheck>> confirmDelivery(String orderId, String code);
  Future<ResultApi<void>> addDeliveryProof(String orderId, String photo);
  Future<ResultApi<void>> reportLockedCode(String orderId);

  /// Null when the user went back.
  Future<ResultApi<String?>> takePhoto();
  Future<ResultApi<String?>> takeLostPhoto();

  /// Uploads [file] to a new path of the order, and returns the path.
  Future<ResultApi<String>> uploadPhoto(
    String orderId,
    OrderPhotoKind kind,
    String file, {
    void Function(double progress)? onProgress,
  });
}
