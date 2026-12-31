import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/domain/entities/shortest_path.dart';

/// A place that the driver goes to for an order.
class RouteStop {
  const RouteStop({
    required this.id,
    required this.isShop,
    this.name,
    this.address,
    this.position,
    this.orderNumber,
  });

  /// Changes with the shop's name, address or place in the order, so a mark on
  /// an old version of the order is not taken for another shop.
  final String id;

  /// False for the customer.
  final bool isShop;
  final String? name;
  final String? address;

  /// An old order can be without it.
  final GeoPosition? position;

  /// Of a shop in a pickup order.
  final String? orderNumber;
}

/// The stops of an order in the order to visit them. All its distances are in
/// metres and in straight lines, so the road is longer.
class OrderRoute {
  const OrderRoute({this.visited = const [], this.left = const [], this.from});

  /// The shops the driver marked, in the order they did.
  final List<RouteStop> visited;

  /// The shops still to visit, then the customer.
  final List<RouteStop> left;

  /// Where the driver was when it was planned.
  final GeoPosition? from;

  int get shopCount =>
      [...visited, ...left].where((stop) => stop.isShop).length;

  List<GeoPosition> get placesLeft => [for (final stop in left) ?stop.position];

  GeoPosition? _before(int index) => index == 0
      ? from ?? visited.lastOrNull?.position
      : left[index - 1].position;

  /// From the stop before [left]`[index]`, or from the driver to the first. Null
  /// when one of the two places is not known.
  double? metersTo(int index) {
    final place = left[index].position;
    final before = _before(index);
    return place == null || before == null ? null : before.metersTo(place);
  }

  /// Null when a place on the way is not known.
  double? get totalMeters {
    var total = 0.0;
    for (var i = 0; i < left.length; i++) {
      final meters = metersTo(i);
      // Without the driver's place it starts at the first stop.
      if (meters == null && (i > 0 || left[i].position == null)) return null;
      total += meters ?? 0;
    }
    return total;
  }
}

/// Whether the order has a route: only the two kinds that go to shops, while it
/// is open.
bool hasRoute(DriverOrder order) =>
    order.status.isOpen &&
    (order.type == OrderType.buy || order.type == OrderType.pickup);

/// The shops left on the shortest whole way from [from] to the customer. The
/// shops without a place are last, before the customer. Once the driver has
/// everything only the customer is left.
///
/// [visited] has the ids of the stops the driver marked.
OrderRoute planRoute(
  DriverOrder order, {
  GeoPosition? from,
  List<String> visited = const [],
}) {
  if (!hasRoute(order)) return const OrderRoute();
  final customer = RouteStop(
    id: 'customer|${order.customerName}|${order.deliveryAddress}',
    isShop: false,
    name: order.customerName,
    address: order.deliveryAddress,
    position: order.delivery,
  );
  if (order.status == OrderStatus.onTheWay) {
    return OrderRoute(left: [customer], from: from);
  }
  final shops = _shopsOf(order);
  final done = [
    for (final id in visited) ...shops.where((shop) => shop.id == id),
  ];
  final rest = shops.where((shop) => !visited.contains(shop.id));
  final known = [
    for (final shop in rest)
      if (shop.position != null) shop,
  ];
  final path = shortestPath(
    [for (final shop in known) shop.position!],
    from: from ?? done.lastOrNull?.position,
    to: customer.position,
  );
  return OrderRoute(
    visited: done,
    left: [
      for (final index in path) known[index],
      for (final shop in rest)
        if (shop.position == null) shop,
      customer,
    ],
    from: from,
  );
}

List<RouteStop> _shopsOf(DriverOrder order) => order.shops.isEmpty
    ? [
        // A pickup from one shop has it in the order itself.
        RouteStop(
          id: 'shop|${order.pickupAddress}',
          isShop: true,
          name: order.storeName ?? order.title,
          address: order.pickupAddress,
          position: order.pickup,
          orderNumber: order.storeOrderNumber,
        ),
      ]
    : [
        for (final (index, shop) in order.shops.indexed)
          RouteStop(
            id: '$index|${shop.name}|${shop.address}',
            isShop: true,
            name: shop.name,
            address: shop.address,
            position: shop.position,
            orderNumber: shop.orderNumber,
          ),
      ];

/// How long the way through all [shops] is, from [from] when it is known. In
/// straight lines, and null when a shop has no place.
double? metersThroughShops(List<OrderShop> shops, GeoPosition? from) {
  final places = [for (final shop in shops) ?shop.position];
  if (places.isEmpty || places.length < shops.length) return null;
  return pathLength([
    ?from,
    for (final index in shortestPath(places, from: from)) places[index],
  ]);
}
