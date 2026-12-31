import 'package:gebha_driver/core/utils/geo_position.dart';

class OrderShop {
  const OrderShop({
    required this.name,
    required this.address,
    this.position,
    this.orderNumber,
  });

  final String name;
  final String address;

  /// An old order can be without it.
  final GeoPosition? position;

  /// Of a pickup order, its number in the shop.
  final String? orderNumber;
}
