import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/bill_request.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const long = 'سوبر ماركت أولاد الحاج عبد الرحمن محمد عبد العزيز بجوار المحطة';
const place = GeoPosition(30.46, 31.18);
const shops = [
  OrderShop(name: long, address: long, position: place),
  OrderShop(name: 'البقال', address: long),
];

DriverOrder order(
  OrderType type,
  OrderStatus status, {
  BillStatus? bill,
  ItemChangeStatus? change,
}) => DriverOrder(
  id: '1',
  number: 123456,
  type: type,
  status: status,
  title: long,
  storeName: long,
  storeOrderNumber: 'AB-123456789',
  customerName: long,
  customerPhone: '00201001234567',
  recipientName: long,
  recipientPhone: '00201001234567',
  description: long,
  note: long,
  pickupAddress: long,
  deliveryAddress: long,
  pickup: place,
  delivery: place,
  shops: shops,
  budget: 1000000,
  itemsTotal: 1234550,
  deliveryFee: 12050,
  serviceFee: 500,
  total: 1247100,
  billStatus: bill,
  billObjection: long,
  itemChange: change == null
      ? null
      : ItemChange(
          id: 'c',
          oldName: long,
          name: long,
          quantity: 99,
          status: change,
        ),
);

/// Every state of the order screens at 320 px. A widget that does not fit
/// throws, which fails the test.
void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(() async {
    AppToast.hide();
    await serviceLocator.reset();
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('the order screens fit, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      Future<void> check(String screen) async {
        expect(tester.takeException(), isNull, reason: screen);
        await expectLater(
          tester,
          meetsGuideline(iOSTapTargetGuideline),
          reason: screen,
        );
      }

      app.tracking.phoneAccess = LocationAccess.turnedOff;
      app.orders
        ..items = const [
          OrderItem(
            id: '000',
            name: long,
            quantity: 99,
            price: 1234550,
            place: long,
            note: long,
          ),
        ]
        ..mine = {'1': order(OrderType.buy, OrderStatus.preparing)}
        ..available = [
          for (final (index, type) in OrderType.values.indexed)
            AvailableOrder(
              id: '$index',
              number: 123456,
              type: type,
              title: type == OrderType.send ? null : long,
              description: long,
              pickupAddress: long,
              shops: shops,
              itemCount: 100,
              budget: 1000000,
              itemsTotal: 1234550,
              deliveryFee: 12050,
              outstandingFee: 12050,
              distanceMeters: 12345,
            ),
        ];
      await app.open(
        tester,
        access: AccountAccess.driver,
        theme: theme,
        language: language,
      );
      await check('list');
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      await check('list, further down');

      final navigator = app.navigation.navigatorKey.currentState!;
      Future<void> visit(String route, Object arguments, String name) async {
        navigator.pushNamed(route, arguments: arguments);
        await tester.pumpAndSettle();
        await check(name);
      }

      for (final available in app.orders.available) {
        await visit(
          AppRoutes.availableOrder,
          available,
          'available ${available.type.name}',
        );
        navigator.pop();
      }
      for (final type in OrderType.values) {
        for (final status in OrderStatus.values) {
          app.orders.mine = {'1': order(type, status)};
          await visit(AppRoutes.order, '1', '${type.name} ${status.name}');
          navigator.pop();
        }
      }
      for (final bill in BillStatus.values) {
        app.orders.mine = {
          '1': order(OrderType.buy, OrderStatus.preparing, bill: bill),
        };
        await visit(AppRoutes.order, '1', 'bill ${bill.name}');
        navigator.pop();
      }
      for (final change in ItemChangeStatus.values) {
        app.orders.mine = {
          '1': order(OrderType.buy, OrderStatus.preparing, change: change),
        };
        await visit(AppRoutes.order, '1', 'change ${change.name}');
        navigator.pop();
      }

      app.orders.mine = {
        '1': order(
          OrderType.buy,
          OrderStatus.preparing,
          bill: BillStatus.objected,
        ),
      };
      await visit(AppRoutes.orderBill, const BillRequest('1'), 'bill form');
      app.orders.mine = {
        '1': const DriverOrder(
          id: '1',
          number: 123456,
          type: OrderType.pickup,
          status: OrderStatus.preparing,
          needsBill: true,
          billStatus: BillStatus.partial,
          shops: [
            OrderShop(
              name: long,
              address: long,
              cost: ShopCost.known,
              itemsTotal: 1234550,
              description: long,
            ),
            OrderShop(name: long, address: long, cost: ShopCost.unknown),
            OrderShop(name: long, address: long, cost: ShopCost.paid),
          ],
        ),
      };
      await visit(AppRoutes.order, '1', 'bills of shops');
      await visit(
        AppRoutes.orderBill,
        const BillRequest('1', shopIndex: 1),
        'bill of a shop',
      );
      await visit(AppRoutes.confirmDelivery, '1', 'confirm delivery');
      app.orders.mine = {'1': order(OrderType.buy, OrderStatus.preparing)};
      await visit(AppRoutes.order, '1', 'buying');
      await tapText(tester, texts.suggestReplacement);
      await check('another item');
    });
  }
}
