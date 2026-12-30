import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

/// What a driver knows about an order before accepting it. The amounts are in
/// piasters.
class AvailableOrder {
  const AvailableOrder({
    required this.id,
    required this.number,
    required this.type,
    this.pickup,
    this.title,
    this.description,
    this.pickupAddress,
    this.shops = const [],
    this.itemCount,
    this.budget,
    this.itemsTotal,
    this.isStorePaid = false,
    this.deliveryFee,
    this.outstandingFee,
    this.distanceMeters,
    this.createdAt,
    this.editedAt,
  });

  final String id;
  final int number;
  final OrderType type;

  /// Only to about a kilometre for a [OrderType.send] order.
  final GeoPosition? pickup;

  /// The names of the shops.
  final String? title;

  /// What is sent.
  final String? description;
  final String? pickupAddress;
  final List<OrderShop> shops;
  final int? itemCount;
  final int? budget;

  /// What the store is paid, when the customer knows it.
  final int? itemsTotal;

  /// The customer already paid the store, so the driver pays it nothing.
  final bool isStorePaid;
  final int? deliveryFee;

  /// An old cancellation fee, collected from the customer for the company.
  final int? outstandingFee;

  /// By road, from the first pickup to the customer.
  final int? distanceMeters;
  final DateTime? createdAt;

  /// When the customer last changed it. Accepting says which version was seen.
  final DateTime? editedAt;
}

/// The nearest first. Orders without a place come last. Without [from] the
/// order of the list stays.
List<AvailableOrder> sortByNearness(
  List<AvailableOrder> orders,
  GeoPosition? from,
) {
  if (from == null) return orders;
  double distanceOf(AvailableOrder order) =>
      order.pickup?.metersTo(from) ?? double.infinity;
  return [...orders]..sort((a, b) => distanceOf(a).compareTo(distanceOf(b)));
}
