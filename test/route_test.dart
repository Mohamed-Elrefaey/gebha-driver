import 'dart:convert';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/theme/app_theme.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/utils/map_links.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/orders/data/repo/visited_stops_imp.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_route.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/domain/entities/shortest_path.dart';
import 'package:gebha_driver/features/orders/presentation/view/map/map_tiles.dart';
import 'package:gebha_driver/features/orders/presentation/view/map/route_map.dart';
import 'package:gebha_driver/features/orders/presentation/view/map/tile_route_map.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/stop_badge.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_orders.dart';
import 'fakes.dart';

/// On one line, so that the right order is easy to see.
GeoPosition at(double longitude) => GeoPosition(30, longitude);

OrderShop shop(String name, double? longitude) => OrderShop(
  name: name,
  address: 'عنوان $name',
  position: longitude == null ? null : at(longitude),
);

DriverOrder order({
  List<OrderShop>? shops,
  OrderStatus status = OrderStatus.accepted,
  double? customer = 31.3,
}) => DriverOrder(
  id: '1',
  number: 1,
  type: OrderType.buy,
  status: status,
  customerName: 'منى',
  deliveryAddress: 'شارع سعد',
  shops: shops ?? [shop('ج', 31.2), shop('أ', 31), shop('ب', 31.1)],
  delivery: customer == null ? null : at(customer),
);

/// The shortest of all the orders, found the long way.
double best(List<GeoPosition> stops, GeoPosition? from, GeoPosition? to) {
  var shortest = double.infinity;
  void visit(List<GeoPosition> done, List<GeoPosition> rest) {
    if (rest.isEmpty) {
      shortest = min(shortest, pathLength([?from, ...done, ?to]));
      return;
    }
    for (var i = 0; i < rest.length; i++) {
      visit([...done, rest[i]], [...rest]..removeAt(i));
    }
  }

  visit([], stops);
  return shortest;
}

List<GeoPosition> randomPlaces(Random random, int count) => [
  for (var i = 0; i < count; i++)
    GeoPosition(30 + random.nextDouble() / 5, 31 + random.nextDouble() / 5),
];

class _BlankTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
        ),
      );
}

class _User extends Fake implements User {
  @override
  String get uid => 'driver';
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  User get currentUser => _User();
}

void main() {
  group('the shortest way', () {
    test('is the best of all the orders up to seven shops', () {
      final random = Random(7);
      for (var count = 0; count <= 6; count++) {
        for (final hasEnds in [true, false]) {
          final stops = randomPlaces(random, count);
          final from = hasEnds ? randomPlaces(random, 1).single : null;
          final to = hasEnds ? randomPlaces(random, 1).single : null;
          final path = shortestPath(stops, from: from, to: to);
          expect([...path]..sort(), List.generate(count, (i) => i));
          expect(
            pathLength([?from, for (final i in path) stops[i], ?to]),
            closeTo(best(stops, from, to), 0.01),
          );
        }
      }
    });

    test('is not the greedy one', () {
      // The nearest shop is on the customer's side, so it comes last.
      final stops = [at(31.01), at(30.98)];
      expect(shortestPath(stops, from: at(31), to: at(31.2)), [1, 0]);
    });

    test('of many shops visits each one once and has no crossing left', () {
      final random = Random(3);
      final stops = randomPlaces(random, 12);
      final path = shortestPath(stops, from: at(31), to: at(31.2));
      expect([...path]..sort(), List.generate(12, (i) => i));
      double length(List<int> path) =>
          pathLength([at(31), for (final i in path) stops[i], at(31.2)]);
      for (var i = 0; i < 11; i++) {
        for (var j = i + 1; j < 12; j++) {
          final turned = [
            ...path.take(i),
            ...path.sublist(i, j + 1).reversed,
            ...path.skip(j + 1),
          ];
          expect(length(turned), greaterThanOrEqualTo(length(path) - 0.01));
        }
      }
    });

    test('of many shops on a line follows the line', () {
      final longitudes = [31.5, 31.1, 31.9, 31.3, 31.7, 31.2, 31.8, 31.4, 31.6];
      final path = shortestPath(
        [for (final longitude in longitudes) at(longitude)],
        from: at(31),
        to: at(32),
      );
      expect([for (final i in path) longitudes[i]], [...longitudes]..sort());
    });
  });

  group('the stops', () {
    List<String?> names(OrderRoute route) => [
      for (final stop in route.left) stop.name,
    ];

    test('go from the driver through the shops to the customer', () {
      final route = planRoute(order(), from: at(30.9));
      expect(names(route), ['أ', 'ب', 'ج', 'منى']);
      expect(route.metersTo(0), closeTo(at(30.9).metersTo(at(31)), 0.01));
      expect(route.totalMeters, closeTo(at(30.9).metersTo(at(31.3)), 1));
    });

    test('without the driver end at the customer', () {
      final route = planRoute(order());
      expect(names(route), ['أ', 'ب', 'ج', 'منى']);
      expect(route.metersTo(0), isNull);
      expect(route.totalMeters, closeTo(at(31).metersTo(at(31.3)), 1));
    });

    test('a shop without a place is the last shop', () {
      final route = planRoute(
        order(shops: [shop('؟', null), shop('ب', 31.1), shop('أ', 31)]),
        from: at(30.9),
      );
      expect(names(route), ['أ', 'ب', '؟', 'منى']);
      expect(route.totalMeters, isNull);
      expect(route.placesLeft, [at(31), at(31.1), at(31.3)]);
    });

    test('a visited shop leaves, and the rest are planned again', () {
      final first = planRoute(order(), from: at(30.9));
      final next = planRoute(
        order(),
        from: at(31),
        visited: [first.left.first.id, 'an old shop'],
      );
      expect(next.visited.single.name, 'أ');
      expect(names(next), ['ب', 'ج', 'منى']);
      expect(next.shopCount, 3);
    });

    test('after the pickup only the customer is left', () {
      final route = planRoute(order(status: OrderStatus.onTheWay));
      expect(route.left.single.isShop, isFalse);
    });

    test('the way through the shops needs all their places', () {
      expect(metersThroughShops([shop('أ', 31), shop('ب', null)], null), null);
      expect(
        metersThroughShops([shop('ب', 31.1), shop('أ', 31)], at(30.9)),
        closeTo(at(30.9).metersTo(at(31.1)), 1),
      );
    });
  });

  test('the visited stops stay on the phone, by order', () async {
    SharedPreferences.setMockInitialValues({});
    final stops = DeviceVisitedStops(_Auth());
    await stops.save('1', ['a', 'b']);
    expect(await stops.read('1'), ['a', 'b']);
    expect(await stops.read('2'), isEmpty);
    await stops.save('1', const []);
    expect(await stops.read('1'), isEmpty);
  });

  group('the links', () {
    const first = GeoPosition(30.1, 31.1);
    const second = GeoPosition(30.2, 31.2);

    test('an iPhone opens Apple Maps, then the browser', () {
      final links = MapLinks.way(first, TargetPlatform.iOS);
      expect(links.first.host, 'maps.apple.com');
      expect(links.first.queryParameters['daddr'], '30.1,31.1');
      expect(links.last.host, 'www.google.com');
    });

    test('Android opens Google Maps, then the browser', () {
      final links = MapLinks.way(first, TargetPlatform.android);
      expect('${links.first}', 'google.navigation:q=30.1,31.1&mode=d');
      expect(links.last.queryParameters['destination'], '30.1,31.1');
      expect(links.last.queryParameters['travelmode'], 'driving');
    });

    test('the whole route is one link with the stops on the way', () {
      final link = MapLinks.route([
        first,
        second,
        first,
      ], TargetPlatform.android).single;
      expect(link.path, '/maps/dir/');
      expect(link.queryParameters['api'], '1');
      expect(link.queryParameters['waypoints'], '30.1,31.1|30.2,31.2');
      expect(link.queryParameters['destination'], '30.1,31.1');
    });

    test('an iPhone gets only the next stop', () {
      expect(
        MapLinks.route([first, second], TargetPlatform.iOS),
        MapLinks.way(first, TargetPlatform.iOS),
      );
    });
  });

  test('there is no map without a key', () {
    expect(MapTiles.forBuild(key: ''), isNull);
    expect(MapTiles.forBuild(key: 'k')!.lightUrl, contains('key=k&'));
  });

  group('the screen', () {
    late DriverHarness app;

    setUp(() => app = DriverHarness());
    tearDown(() async {
      AppToast.hide();
      await serviceLocator.reset();
    });

    Future<void> open(WidgetTester tester, DriverOrder order) async {
      app.orders.mine = {'1': order};
      app.tracking.position = Success(FakeTrackingRepo.at(0, 30, 30.9));
      await app.open(tester, access: AccountAccess.driver);
      app.navigation.navigatorKey.currentState!.pushNamed(
        AppRoutes.order,
        arguments: '1',
      );
      await tester.pumpAndSettle();
    }

    List<String> shopsInOrder(WidgetTester tester) {
      final shops = [
        for (final name in ['أ', 'ب', 'ج'])
          (name, tester.getTopLeft(find.text(name)).dy),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      return [for (final (name, _) in shops) name];
    }

    testWidgets('lists the stops in order and draws them on the map', (
      tester,
    ) async {
      await open(tester, order());
      expect(shopsInOrder(tester), ['أ', 'ب', 'ج']);
      expect(find.text('أول محل'), findsOneWidget);
      expect(find.text('تالت محل'), findsOneWidget);
      expect(find.text('المحطة الجاية'), findsOneWidget);
      expect(find.textContaining('من مكانك'), findsWidgets);
      expect(app.map.stops.map((stop) => (stop.number, stop.place)), [
        (1, at(31)),
        (2, at(31.1)),
        (3, at(31.2)),
        (null, at(31.3)),
      ]);
      expect(app.map.driver!.value, at(30.9));

      await tapText(tester, 'افتح المسار كله');
      expect(app.phoneApps.routes.single, [
        at(31),
        at(31.1),
        at(31.2),
        at(31.3),
      ]);
    });

    testWidgets('a tick moves to the next stop and is kept', (tester) async {
      await open(tester, order());
      await tester.ensureVisible(find.text('خلصت المحل ده').first);
      await tester.tap(find.text('خلصت المحل ده').first);
      await tester.pumpAndSettle();
      expect(app.visitedStops.saved['1'], hasLength(1));
      expect(app.map.stops.map((stop) => stop.number), [2, 3, null]);
      final next = tester.widget<StopBadge>(
        find.byWidgetPredicate((w) => w is StopBadge && w.isNext),
      );
      expect(next.number, 2);

      app.navigation.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      app.navigation.navigatorKey.currentState!.pushNamed(
        AppRoutes.order,
        arguments: '1',
      );
      await tester.pumpAndSettle();
      expect(app.map.stops, hasLength(3));

      await tapText(tester, 'لسه مخلصتوش');
      expect(app.visitedStops.saved['1'], isEmpty);
      expect(app.map.stops, hasLength(4));
    });

    testWidgets('moving does not sort the list again, a refresh does', (
      tester,
    ) async {
      await open(
        tester,
        order(
          customer: null,
          shops: [shop('أ', 31), shop('ب', 31.1), shop('ج', 31.2)],
        ),
      );
      expect(shopsInOrder(tester), ['أ', 'ب', 'ج']);
      app.tracking.positions!.add(Success(FakeTrackingRepo.at(60, 30, 31.4)));
      await tester.pumpAndSettle();
      expect(app.map.driver!.value, at(31.4));
      expect(shopsInOrder(tester), ['أ', 'ب', 'ج']);

      await tester.ensureVisible(find.byIcon(Icons.refresh));
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(shopsInOrder(tester), ['ج', 'ب', 'أ']);
    });

    testWidgets('after the pickup only the customer is left', (tester) async {
      await open(tester, order(status: OrderStatus.onTheWay));
      expect(app.map.stops.single.place, at(31.3));
      expect(find.text('اتجاهات'), findsOneWidget);
      expect(find.text('افتح المسار كله'), findsNothing);
    });

    testWidgets('without a map or a place the list still works', (
      tester,
    ) async {
      app.map.isAvailable = false;
      app.tracking.phoneAccess = LocationAccess.denied;
      await open(
        tester,
        order(shops: [shop('ب', null), shop('أ', 31), shop('ج', 31.2)]),
      );
      expect(app.map.stops, isEmpty);
      expect(shopsInOrder(tester), ['أ', 'ج', 'ب']);
      expect(find.textContaining('مكانه مش متحدد'), findsOneWidget);
      expect(find.textContaining('من مكانك'), findsNothing);
    });

    testWidgets('an iPhone is offered only the next stop', (tester) async {
      app.phoneApps.opensWholeRoute = false;
      await open(tester, order());
      expect(find.text('افتح المسار كله'), findsNothing);
      expect(find.text(texts.openNextStop), findsOneWidget);
    });

    testWidgets('an available order says how many shops it has', (
      tester,
    ) async {
      await app.open(tester, access: AccountAccess.driver);
      final navigator = app.navigation.navigatorKey.currentState!;
      Future<void> show(List<OrderShop> shops) async {
        final order = AvailableOrder(
          id: '1',
          number: 1,
          type: OrderType.buy,
          shops: shops,
        );
        app.orders.available = [order];
        navigator.pushNamed(AppRoutes.availableOrder, arguments: order);
        await tester.pumpAndSettle();
      }

      await show([shop('أ', 31), shop('ب', 31.1)]);
      expect(find.text('عدد المحلات'), findsOneWidget);
      expect(find.text('المشوار على المحلات'), findsOneWidget);
      navigator.pop();
      await show([shop('أ', 31), shop('ب', null)]);
      expect(find.text('عدد المحلات'), findsOneWidget);
      expect(find.text('المشوار على المحلات'), findsNothing);
    });
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('the map fits 320 px, ${theme.name} $language', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final driver = ValueNotifier<GeoPosition?>(null);
      addTearDown(driver.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme == ThemeMode.dark ? AppTheme.dark : AppTheme.light,
          locale: language,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 240,
                child: RouteMapView(
                  tiles: const MapTiles.tomTom('test'),
                  tileProvider: _BlankTiles(),
                  driver: driver,
                  stops: [
                    for (var i = 1; i <= 12; i++)
                      RouteMarker(place: at(31 + i / 100), number: i),
                    RouteMarker(place: at(31.2)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      // The tiles are decoded outside the fake clock.
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(Skeleton), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.two_wheeler), findsNothing);
      driver.value = at(30.99);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.two_wheeler), findsOneWidget);
      expect(find.byType(StopBadge), findsNWidgets(13));
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.zoom_out_map));
      await tester.pumpAndSettle();
      expect(find.byType(StopBadge), findsNWidgets(13));
      expect(find.textContaining('TomTom'), findsOneWidget);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    });
  }
}
