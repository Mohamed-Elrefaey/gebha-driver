import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/tracking/data/model/position_dto.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';

import 'fake_orders.dart';
import 'fakes.dart';

void main() {
  group('sharing', () {
    late FakeTrackingRepo tracking;
    late LocationCubit location;

    setUp(() async {
      tracking = FakeTrackingRepo();
      location = locationCubitOf(tracking);
      await location.load();
    });
    tearDown(() => location.close());

    Future<void> move(int seconds, double latitude) async {
      tracking.positions!.add(
        Success(FakeTrackingRepo.at(seconds, latitude, 31.18)),
      );
      await pumpEventQueue();
    }

    test('every 15 seconds or 50 metres, and only for open orders', () async {
      expect(tracking.isWatching, isFalse);
      location.follow({'o1'});
      await move(0, 30.46);
      await move(5, 30.4601); // 11 metres
      await move(14, 30.4602);
      expect(tracking.shared, hasLength(1));
      await move(15, 30.4602);
      expect(tracking.shared, hasLength(2));
      await move(17, 30.4607); // 55 metres
      expect(tracking.shared, hasLength(3));
      expect(tracking.shared.last.$1, {'o1'});

      // A new order gets the next position at once.
      location.follow({'o1', 'o2'});
      await move(18, 30.4607);
      expect(tracking.shared.last.$1, {'o1', 'o2'});

      location.follow(const {});
      expect(tracking.isWatching, isFalse);
    });

    test('a failed write is tried with the next position', () async {
      location.follow({'o1'});
      tracking.shareResult = const AppError('x');
      await move(0, 30.46);
      tracking.shareResult = const Success(null);
      await move(5, 30.46);
      await move(10, 30.46);
      expect(tracking.shared, hasLength(2));
    });

    test('turning the location off stops it until it is back', () async {
      location.follow({'o1'});
      tracking.phoneAccess = LocationAccess.turnedOff;
      tracking.positions!.add(const AppError('off'));
      await pumpEventQueue();
      expect(tracking.isWatching, isFalse);
      tracking.phoneAccess = LocationAccess.granted;
      await location.load();
      expect(tracking.isWatching, isTrue);
    });

    test('nothing is watched without the permission', () async {
      tracking.phoneAccess = LocationAccess.denied;
      await location.load();
      location.follow({'o1'});
      expect(tracking.positions, isNull);
      expect(tracking.requests, 0);
      await location.allow();
      expect(tracking.isWatching, isTrue);
    });
  });

  test('exactly the fields that the rules accept', () {
    final still = PositionDto.toMap(FakeTrackingRepo.at(0, 30.46, 31.18));
    expect(still.keys, {'location', 'updatedAt'});
    expect(still['location'], const GeoPoint(30.46, 31.18));
    final moving = PositionDto.toMap(
      DriverPosition(
        place: FakeTrackingRepo.at(0, 30, 31).place,
        at: DateTime(2026),
        heading: 90,
      ),
    );
    expect(moving['heading'], 90);
  });

  group('the app', () {
    late DriverHarness app;
    setUp(() => app = DriverHarness());
    tearDown(serviceLocator.reset);

    DriverOrder order(OrderStatus status) =>
        DriverOrder(id: 'o1', number: 1, type: OrderType.send, status: status);

    testWidgets('it explains before it asks', (tester) async {
      app.tracking.phoneAccess = LocationAccess.denied;
      await app.open(tester, access: AccountAccess.driver);
      expect(find.text('شوف الأقرب ليك الأول'), findsOneWidget);
      expect(app.tracking.requests, 0);

      app.orders.change(
        () => app.orders.mine = {'o1': order(OrderStatus.accepted)},
      );
      await tester.pumpAndSettle();
      expect(find.text('خلّي العميل يشوف مكانك'), findsOneWidget);
      await tapText(tester, 'اسمح بالموقع');
      expect(app.tracking.requests, 1);
      expect(find.text('خلّي العميل يشوف مكانك'), findsNothing);
      expect(app.tracking.isWatching, isTrue);
    });

    testWidgets('it stops when the order closes or the driver signs out', (
      tester,
    ) async {
      app.orders.mine = {'o1': order(OrderStatus.onTheWay)};
      await app.open(tester, access: AccountAccess.driver);
      expect(app.tracking.isWatching, isTrue);
      app.orders.change(
        () => app.orders.mine = {'o1': order(OrderStatus.delivered)},
      );
      await tester.pumpAndSettle();
      expect(app.tracking.isWatching, isFalse);

      app.orders.change(
        () => app.orders.mine = {'o1': order(OrderStatus.onTheWay)},
      );
      await tester.pumpAndSettle();
      expect(app.tracking.isWatching, isTrue);
      app.session.end('خلصت');
      await tester.pumpAndSettle();
      expect(app.tracking.isWatching, isFalse);
    });

    testWidgets('coming back from the settings reads the permission', (
      tester,
    ) async {
      app.tracking.phoneAccess = LocationAccess.deniedForever;
      await app.open(tester, access: AccountAccess.driver);
      expect(find.text('افتح إعدادات التطبيق'), findsOneWidget);
      app.tracking.phoneAccess = LocationAccess.granted;
      await resumeApp(tester);
      expect(find.text('افتح إعدادات التطبيق'), findsNothing);
    });
  });
}
