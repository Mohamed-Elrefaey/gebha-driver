import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/code_check.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';

abstract interface class OrdersDataSource {
  Stream<List<AvailableOrder>> watchAvailable();

  /// Null when the order is not available any more.
  Stream<AvailableOrder?> watchAvailableOrder(String orderId);
  Stream<List<DriverOrder>> watchMine();

  /// Null for an order this app version cannot read.
  Stream<DriverOrder?> watchOrder(String orderId);
  Stream<List<OrderItem>> watchItems(String orderId);

  Future<void> accept(String orderId, {required DateTime? seenEditedAt});
  Future<void> advance(String orderId, OrderStatus status);

  /// [shopIndex] says which shop of a pickup order the bill is of.
  Future<BillStatus> submitBill(
    String orderId,
    int itemsTotal,
    String photo, {
    int? shopIndex,
  });
  Future<void> proposeItemChange(ItemProposal proposal);
  Future<void> withdrawItemChange(String orderId, String changeId);
  Future<CodeCheck> confirmDelivery(String orderId, String code);
  Future<void> addDeliveryProof(String orderId, String photo);

  /// Tells the support that the code of the order is locked.
  Future<void> reportLockedCode(String orderId);

  /// Null when the user went back.
  Future<String?> takePhoto();

  /// The photo taken while Android had closed the app, or null.
  Future<String?> takeLostPhoto();

  /// Uploads [file] to a new path of the order, and returns the path.
  Future<String> uploadPhoto(
    String orderId,
    OrderPhotoKind kind,
    String file, {
    void Function(double progress)? onProgress,
  });
}
