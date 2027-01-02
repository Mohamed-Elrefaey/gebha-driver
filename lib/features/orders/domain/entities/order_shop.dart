import 'package:gebha_driver/core/utils/geo_position.dart';

class OrderShop {
  const OrderShop({
    required this.name,
    required this.address,
    this.position,
    this.orderNumber,
    this.cost,
    this.itemsTotal,
    this.description,
    this.photo,
    this.billPhoto,
  });

  final String name;
  final String address;

  /// An old order can be without it.
  final GeoPosition? position;

  // The rest is only in a pickup order.

  /// The number of the order in the shop.
  final String? orderNumber;

  /// Null in an older order, which has one cost for all its shops.
  final ShopCost? cost;

  /// In piasters. An unknown cost gets it from the driver's bill.
  final int? itemsTotal;
  final String? description;

  /// Storage paths of the customer's photo of the order, and of the bill.
  final String? photo;
  final String? billPhoto;

  /// The driver asks the shop for the cost, and sends its bill.
  bool get needsBill => cost == ShopCost.unknown;
}

/// What the customer knows about the cost in a shop. The names are the ones of
/// `costMode` in the database.
enum ShopCost {
  known,
  unknown,

  /// The customer has paid the shop.
  paid,
}
