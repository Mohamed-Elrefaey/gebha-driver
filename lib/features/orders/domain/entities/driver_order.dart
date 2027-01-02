import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

/// An order this driver accepted. The amounts are in piasters.
class DriverOrder {
  const DriverOrder({
    required this.id,
    required this.number,
    required this.type,
    required this.status,
    this.title,
    this.customerName,
    this.customerPhone,
    this.description,
    this.note,
    this.pickupAddress,
    this.deliveryAddress,
    this.pickup,
    this.delivery,
    this.shops = const [],
    this.storeName,
    this.storeOrderNumber,
    this.recipientName,
    this.recipientPhone,
    this.budget,
    this.itemsTotal,
    this.isStorePaid = false,
    this.needsBill = false,
    this.deliveryFee,
    this.serviceFee,
    this.outstandingFee,
    this.discount,
    this.total,
    this.billStatus,
    this.billObjection,
    this.itemChange,
    this.billPhoto,
    this.pickupPhoto,
  });

  final String id;
  final int number;
  final OrderType type;
  final OrderStatus status;
  final String? title;
  final String? customerName;

  /// Stored as `0020...`. The server takes it away when the order ends.
  final String? customerPhone;
  final String? description;
  final String? note;
  final String? pickupAddress;
  final String? deliveryAddress;

  /// The places of the two addresses. An old order can be without them.
  final GeoPosition? pickup;
  final GeoPosition? delivery;

  /// Of a buy order, or a pickup one from several shops, in the order to visit
  /// them.
  final List<OrderShop> shops;
  final String? storeName;
  final String? storeOrderNumber;
  final String? recipientName;

  /// Stored as `0020...`.
  final String? recipientPhone;
  final int? budget;
  final int? itemsTotal;

  /// The customer already paid the store, so the driver pays it nothing.
  final bool isStorePaid;

  /// Of a pickup order, whose cost the customer did not know.
  final bool needsBill;

  final int? deliveryFee;
  final int? serviceFee;

  /// The customer's late cancellation fees of earlier orders. The driver
  /// collects it for the company, and it is part of [total].
  final int? outstandingFee;

  /// Taken off what the customer pays. Gebha adds it to the driver's wallet.
  final int? discount;

  /// What the customer pays. Null while the cost is not known.
  final int? total;
  final BillStatus? billStatus;
  final String? billObjection;

  /// The last one proposed, answered or not.
  final ItemChange? itemChange;

  /// The Storage path of the bill's photo, once the bill was sent with one.
  final String? billPhoto;

  /// The Storage path of the customer's photo of what to pick up.
  final String? pickupPhoto;

  /// Each shop of a pickup order has its own cost, details and photos. Those of
  /// the order are then only for older apps.
  bool get hasOwnCosts =>
      type == OrderType.pickup && shops.any((shop) => shop.cost != null);

  /// The first shop whose bill is still missing, or null.
  int? get nextBill {
    final index = shops.indexWhere(
      (shop) => shop.needsBill && shop.itemsTotal == null,
    );
    return index < 0 ? null : index;
  }

  /// It cannot leave without one.
  bool get requiresBill => type == OrderType.buy || needsBill;

  bool get hasPendingChange => itemChange?.status == ItemChangeStatus.pending;

  /// The server checks the same before the order leaves or is delivered.
  bool get billAllowsDelivery =>
      (billStatus == null && !requiresBill) ||
      billStatus == BillStatus.open ||
      billStatus == BillStatus.approved;

  /// The driver can enter the cost, or correct it until the customer approves. A
  /// pickup shop can ask for money even when the customer said it was paid.
  bool get canEditBill =>
      (type == OrderType.buy || type == OrderType.pickup) &&
      (status == OrderStatus.preparing || status == OrderStatus.onTheWay) &&
      billStatus != BillStatus.approved &&
      !hasPendingChange;

  /// Items change only before the bill is entered.
  bool get canChangeItems =>
      type == OrderType.buy &&
      status == OrderStatus.preparing &&
      billStatus == null;
}

/// The names are stored in Firestore as an order's `billStatus`.
enum BillStatus {
  /// The bill of another shop is still missing.
  partial,
  open,
  overBudget,
  approved,
  objected,
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.price,
    this.place,
    this.note,
  });

  final String id;
  final String name;
  final int quantity;
  final int? price;

  /// The name of its shop.
  final String? place;
  final String? note;
}

class OrderView {
  const OrderView({required this.order, required this.items});

  final DriverOrder order;
  final List<OrderItem> items;
}
