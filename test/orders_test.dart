import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/six_digit_field.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/orders/data/model/available_order_dto.dart';
import 'package:gebha_driver/features/orders/data/model/driver_order_dto.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/available_order_screen.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/order_screen.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/available_order_card.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const near = GeoPosition(30.46, 31.18);
const far = GeoPosition(30.50, 31.25);

AvailableOrder waiting(String id, {GeoPosition? pickup, OrderType? type}) =>
    AvailableOrder(
      id: id,
      number: int.parse(id),
      type: type ?? OrderType.pickup,
      title: 'محل $id',
      pickup: pickup,
      pickupAddress: 'المحطة',
      itemsTotal: 20000,
      deliveryFee: 4000,
      distanceMeters: 8000,
    );

DriverOrder accepted({
  OrderType type = OrderType.send,
  OrderStatus status = OrderStatus.accepted,
  int? itemsTotal,
  BillStatus? billStatus,
  ItemChange? itemChange,
}) => DriverOrder(
  id: '1',
  number: 1,
  type: type,
  status: status,
  customerName: 'منى',
  title: 'الفرن',
  description: type == OrderType.send ? 'ورق' : null,
  shops: [
    if (type == OrderType.buy) const OrderShop(name: 'الفرن', address: 'السوق'),
  ],
  pickupAddress: 'المحطة',
  deliveryAddress: 'شارع سعد',
  recipientPhone: type == OrderType.send ? '00201001234567' : null,
  budget: type == OrderType.buy ? 20000 : null,
  deliveryFee: 4000,
  serviceFee: 0,
  itemsTotal: itemsTotal,
  billStatus: billStatus,
  itemChange: itemChange,
);

const change = ItemChange(
  id: 'c1',
  oldName: 'عيش',
  name: 'فينو',
  quantity: 5,
  status: ItemChangeStatus.pending,
);

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(() async {
    AppToast.hide();
    await serviceLocator.reset();
  });

  Future<void> openOrder(WidgetTester tester, DriverOrder order) async {
    app.orders
      ..mine = {'1': order}
      ..items = const [OrderItem(id: '000', name: 'عيش', quantity: 10)];
    await app.open(tester, access: AccountAccess.driver);
    app.navigation.navigatorKey.currentState!.pushNamed(
      AppRoutes.order,
      arguments: '1',
    );
    await tester.pumpAndSettle();
  }

  bool isEnabled(WidgetTester tester, String title) =>
      tester
          .widget<CustomButton>(
            find.byWidgetPredicate(
              (widget) => widget is CustomButton && widget.title == title,
            ),
          )
          .onTap !=
      null;

  testWidgets('a pickup from several shops shows each one', (tester) async {
    await openOrder(
      tester,
      const DriverOrder(
        id: '1',
        number: 1,
        type: OrderType.pickup,
        status: OrderStatus.accepted,
        storeName: 'الفرن، البقال',
        shops: [
          OrderShop(
            name: 'الفرن',
            address: 'السوق',
            position: far,
            orderNumber: '77',
          ),
          OrderShop(name: 'البقال', address: 'المحطة', position: near),
        ],
      ),
    );
    expect(find.text('الفرن'), findsOneWidget);
    expect(find.text('البقال'), findsOneWidget);
    expect(find.textContaining('77'), findsOneWidget);
    // One for each shop. The customer's place is not known.
    expect(find.text('اتجاهات'), findsNWidgets(2));
    // The nearest shop is the first stop.
    await tester.ensureVisible(find.text('اتجاهات').first);
    await tester.tap(find.text('اتجاهات').first);
    expect(app.phoneApps.ways, [near]);
  });

  testWidgets('the driver calls the customer and opens the ways', (
    tester,
  ) async {
    DriverOrder order(OrderType type, OrderStatus status) => DriverOrder(
      id: '1',
      number: 1,
      type: type,
      status: status,
      customerName: 'منى',
      customerPhone: '00201001234567',
      recipientPhone: type == OrderType.send ? '00201111111111' : null,
      shops: [
        if (type == OrderType.buy)
          const OrderShop(name: 'الفرن', address: 'السوق', position: far),
      ],
      pickup: far,
      delivery: near,
    );
    Future<void> tap(String title, {int index = 0}) async {
      await tester.ensureVisible(find.text(title).at(index));
      await tester.tap(find.text(title).at(index));
      await tester.pump();
    }

    await openOrder(tester, order(OrderType.buy, OrderStatus.accepted));
    expect(find.textContaining('0100 123 4567'), findsOneWidget);
    await tap('اتجاهات');
    await tap('اتجاهات', index: 1);
    await tap('اتصل بالعميل');
    expect(app.phoneApps.ways, [far, near]);
    expect(app.phoneApps.dialed, ['+201001234567']);

    app.phoneApps.canOpen = false;
    await tap('اتجاهات', index: 1);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('مقدرناش نفتح الخريطة'), findsOneWidget);
    AppToast.hide();

    app.orders.change(
      () => app.orders.mine['1'] = order(OrderType.send, OrderStatus.accepted),
    );
    await tester.pumpAndSettle();
    await tap('الاتجاهات لمكان الاستلام');
    await tap('الاتجاهات للمستلم');
    await tap('اتصل بالمستلم');
    AppToast.hide();
    expect(app.phoneApps.ways.skip(3), [far, near]);
    expect(app.phoneApps.dialed.last, '+201111111111');

    app.orders.change(
      () => app.orders.mine['1'] = order(OrderType.buy, OrderStatus.delivered),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('اتجاهات'), findsNothing);
    expect(find.text('اتصل بالعميل'), findsNothing);
  });

  Future<void> endToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  group('the list', () {
    testWidgets('new orders appear by themselves, the nearest first', (
      tester,
    ) async {
      await app.open(tester, access: AccountAccess.driver);
      expect(find.text('مفيش طلبات دلوقتي'), findsOneWidget);

      app.orders.change(
        () => app.orders.available = [
          waiting('1', pickup: far),
          waiting('2'),
          waiting('3', pickup: near),
        ],
      );
      await tester.pumpAndSettle();
      final cards = tester.widgetList<AvailableOrderCard>(
        find.byType(AvailableOrderCard, skipOffstage: false),
      );
      expect(cards.map((card) => card.order.id), ['3', '1', '2']);

      app.orders.change(() => app.orders.available = []);
      await tester.pumpAndSettle();
      expect(find.text('مفيش طلبات دلوقتي'), findsOneWidget);
    });

    testWidgets('an offline driver sees no new orders, and comes back', (
      tester,
    ) async {
      app.orders.available = [waiting('1')];
      app.account.profile = const Success(
        DriverProfile(
          name: 'محمد',
          phone: '+201001234567',
          wantsNewOrders: false,
        ),
      );
      await app.open(tester, access: AccountAccess.driver);
      expect(find.text('أنت أوفلاين دلوقتي'), findsOneWidget);
      expect(find.byType(AvailableOrderCard), findsNothing);
      await tapText(tester, 'ارجع أونلاين');
      expect(app.account.savedNewOrders, [true]);
    });

    testWidgets('it loads with a skeleton and retries after an error', (
      tester,
    ) async {
      app.orders.isSilent = true;
      app.session.access = AccountAccess.driver;
      await app.start(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Skeleton), findsOneWidget);
      await tester.pumpWidget(const SizedBox());

      app.orders
        ..isSilent = false
        ..listError = 'فشل';
      await app.open(tester, access: AccountAccess.driver);
      expect(find.text('فشل'), findsOneWidget);
      app.orders
        ..listError = null
        ..available = [waiting('1')];
      await tapText(tester, 'جرّب تاني');
      expect(find.text('محل 1'), findsOneWidget);
    });

    testWidgets('pulling down reads the orders again', (tester) async {
      await app.open(tester, access: AccountAccess.driver);
      app.orders.available = [waiting('1')];
      await tester.fling(
        find.text('مفيش طلبات دلوقتي'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('محل 1'), findsOneWidget);
    });
  });

  testWidgets('a discount is taken off what the driver collects', (
    tester,
  ) async {
    final order = DriverOrderDto.fromMap('1', {
      'number': 1,
      'type': 'pickup',
      'title': 'محل 1',
      'status': 'accepted',
      'costMode': 'paid',
      'deliveryFee': 4000,
      'discount': 1500,
      'total': 2500,
    })!;
    tester.view.physicalSize = const Size(320, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openOrder(tester, order);

    expect(find.text('- ${formatPrice(1500)}'), findsOneWidget);
    expect(find.textContaining('الخصم على الشركة'), findsOneWidget);
    expect(find.text(formatPrice(2500)), findsOneWidget);
  });

  testWidgets('an old cancellation fee is collected for the company', (
    tester,
  ) async {
    final order = DriverOrderDto.fromMap('1', {
      'number': 1,
      'type': 'pickup',
      'title': 'محل 1',
      'status': 'accepted',
      'costMode': 'paid',
      'deliveryFee': 4000,
      'outstandingFee': 2500,
      'total': 6500,
    })!;
    expect(order.outstandingFee, 2500);
    tester.view.physicalSize = const Size(320, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openOrder(tester, order);

    expect(find.text('رسم إلغاء قديم (للشركة)'), findsOneWidget);
    expect(find.text(formatPrice(2500)), findsOneWidget);
    expect(find.text(formatPrice(6500)), findsOneWidget);
    expect(
      find.text('حصّله من العميل مع الحساب، وهو من حق الشركة مش ليك.'),
      findsOneWidget,
    );
    expect(
      find.text('هتحصّل من العميل رسوم التوصيل ورسم الإلغاء القديم بس.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing about an old fee shows when there is none', (
    tester,
  ) async {
    await openOrder(tester, accepted(type: OrderType.pickup));
    expect(find.textContaining('رسم إلغاء'), findsNothing);
    expect(find.textContaining('من حق الشركة'), findsNothing);
  });

  testWidgets('an old cancellation fee is shown before accepting', (
    tester,
  ) async {
    AvailableOrder read(String id, Object? fee) => AvailableOrderDto.fromMap(
      id,
      {'number': 1, 'type': 'send', 'deliveryFee': 4000, 'outstandingFee': fee},
    )!;
    app.orders.available = [read('1', 2500), read('2', null), read('3', 0)];
    await app.open(tester, access: AccountAccess.driver);
    const label = 'رسم إلغاء قديم (للشركة)';
    // Only on the card of the order that has one.
    expect(find.text(label), findsOneWidget);
    expect(find.textContaining('25'), findsOneWidget);

    Future<void> visit(AvailableOrder order) async {
      app.navigation.navigatorKey.currentState!.pushNamed(
        AppRoutes.availableOrder,
        arguments: order,
      );
      await tester.pumpAndSettle();
    }

    await visit(app.orders.available.first);
    expect(find.text(label), findsOneWidget);
    expect(find.textContaining('25'), findsOneWidget);
    expect(find.textContaining('من حق الشركة'), findsOneWidget);

    await visit(app.orders.available[1]);
    expect(find.text(label), findsNothing);
    expect(find.textContaining('من حق الشركة'), findsNothing);
  });

  testWidgets('a store the customer paid is shown before and after accepting', (
    tester,
  ) async {
    const paid = 'الحساب مدفوع، متدفعش حاجة للمحل';
    final data = {
      'number': 1,
      'type': 'pickup',
      'title': 'محل 1',
      'costMode': 'paid',
      'deliveryFee': 4000,
    };
    app.orders
      ..available = [AvailableOrderDto.fromMap('1', data)!]
      ..mine = {
        '1': DriverOrderDto.fromMap('1', {
          ...data,
          'status': 'accepted',
          'total': 4000,
        })!,
      };
    await app.open(tester, access: AccountAccess.driver);
    app.navigation.navigatorKey.currentState!.pushNamed(
      AppRoutes.availableOrder,
      arguments: app.orders.available.single,
    );
    await tester.pumpAndSettle();
    expect(find.text(paid), findsOneWidget);
    expect(find.text('مش معروف'), findsNothing);

    app.navigation.navigatorKey.currentState!.pushReplacementNamed(
      AppRoutes.order,
      arguments: '1',
    );
    await tester.pumpAndSettle();
    expect(find.byType(OrderScreen), findsOneWidget);
    expect(find.text(paid), findsOneWidget);
    expect(find.text('الإجمالي لسه ما اتحددش'), findsNothing);
  });

  testWidgets("a pickup order shows the customer's photo", (tester) async {
    const path = 'orders/1/pickup/p1.jpg';
    app.orders.mine = {
      '1': DriverOrderDto.fromMap('1', {
        'number': 1,
        'type': 'pickup',
        'status': 'accepted',
        'pickupPhoto': path,
      })!,
    };
    await app.open(tester, access: AccountAccess.driver);
    app.navigation.navigatorKey.currentState!.pushNamed(
      AppRoutes.order,
      arguments: '1',
    );
    await tester.pumpAndSettle();
    expect(find.text('صورة من العميل'), findsOneWidget);
    expect(app.photos.loaded, [path]);
  });

  group('accepting', () {
    Future<void> openWaiting(WidgetTester tester) async {
      app.orders.available = [waiting('1', pickup: near)];
      await app.open(tester, access: AccountAccess.driver);
      await tapText(tester, 'محل 1');
      expect(find.byType(AvailableOrderScreen), findsOneWidget);
    }

    testWidgets('it opens the order with its customer', (tester) async {
      await openWaiting(tester);
      expect(find.text('شارع سعد'), findsNothing);
      app.orders.onAction = (_) => app.orders.change(() {
        app.orders
          ..available = []
          ..mine = {'1': accepted()};
      });
      await tapText(tester, 'اقبل الطلب');
      expect(app.orders.actions, [('accept', '1')]);
      expect(find.byType(OrderScreen), findsOneWidget);
      expect(find.byType(AvailableOrderScreen), findsNothing);
      expect(find.text('منى'), findsOneWidget);
      expect(find.text('شارع سعد'), findsOneWidget);
      await endToast(tester);
    });

    testWidgets('it shows what the customer edited, and says what was seen', (
      tester,
    ) async {
      AvailableOrder read(String text, [Timestamp? editedAt]) =>
          AvailableOrderDto.fromMap('1', {
            'number': 1,
            'type': 'send',
            'description': text,
            'editedAt': ?editedAt,
          })!;
      app.orders.available = [read('ورق')];
      await app.open(tester, access: AccountAccess.driver);
      app.navigation.navigatorKey.currentState!.pushNamed(
        AppRoutes.availableOrder,
        arguments: app.orders.available.first,
      );
      await tester.pumpAndSettle();
      app.orders.actionError = 'العميل لسه معدّل الطلب ده';
      await tapText(tester, 'اقبل الطلب');
      expect(app.orders.seenEditedAt, isNull);
      expect(find.text('العميل لسه معدّل الطلب ده'), findsOneWidget);
      await endToast(tester);

      final edited = Timestamp.fromMillisecondsSinceEpoch(5000);
      app.orders.change(() => app.orders.available = [read('كتب', edited)]);
      await tester.pumpAndSettle();
      expect(find.text('كتب'), findsOneWidget);
      expect(find.text('ورق'), findsNothing);
      await tapText(tester, 'اقبل الطلب');
      expect(app.orders.seenEditedAt, edited.toDate());
      await endToast(tester);
    });

    Future<void> openFromPush(WidgetTester tester) async {
      await app.open(tester, access: AccountAccess.driver);
      app.push.tap(
        const NotificationTarget(
          type: NotificationType.availableOrder,
          orderId: '1',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AvailableOrderScreen), findsOneWidget);
    }

    testWidgets('a push about a new order leads to accepting it', (
      tester,
    ) async {
      app.orders.available = [waiting('1', pickup: near)];
      await openFromPush(tester);
      expect(find.text('محل 1'), findsOneWidget);
      app.orders.onAction = (_) => app.orders.change(() {
        app.orders
          ..available = []
          ..mine = {'1': accepted()};
      });
      await tapText(tester, 'اقبل الطلب');
      expect(find.byType(OrderScreen), findsOneWidget);
      await endToast(tester);
    });

    testWidgets('a push about an order that is gone says so', (tester) async {
      await openFromPush(tester);
      expect(find.text('الطلب ده مبقاش متاح'), findsOneWidget);
      expect(find.text('اقبل الطلب'), findsNothing);
    });

    testWidgets('an order from a push loads again after an error', (
      tester,
    ) async {
      app.orders
        ..available = [waiting('1', pickup: near)]
        ..listError = 'فشل';
      await openFromPush(tester);
      expect(find.text('اقبل الطلب'), findsNothing);
      app.orders.listError = null;
      await tester.tap(
        find.descendant(
          of: find.byType(AvailableOrderScreen),
          matching: find.text('جرّب تاني'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('اقبل الطلب'), findsOneWidget);
    });

    testWidgets('the driver who was late is told and stays', (tester) async {
      await openWaiting(tester);
      app.orders.actionError = 'سواق تاني سبقك';
      await tapText(tester, 'اقبل الطلب');
      expect(find.text('سواق تاني سبقك'), findsOneWidget);
      expect(find.byType(AvailableOrderScreen), findsOneWidget);

      app.orders.change(() => app.orders.available = []);
      await tester.pumpAndSettle();
      expect(find.text('الطلب ده مبقاش متاح'), findsOneWidget);
      expect(find.text('اقبل الطلب'), findsNothing);
      await endToast(tester);
    });
  });

  group('the order', () {
    testWidgets('a package goes through its statuses in order', (tester) async {
      await openOrder(tester, accepted());
      expect(find.textContaining('0100 123 4567'), findsOneWidget);
      app.orders.onAction = (action) {
        if (action case ('advance', _, final OrderStatus status)) {
          app.orders.change(
            () => app.orders.mine = {'1': accepted(status: status)},
          );
        }
      };
      await tapText(tester, 'رايح أستلم الحاجة');
      await tapText(tester, 'استلمت الحاجة، رايح للمستلم');
      expect(app.orders.actions, [
        ('advance', '1', OrderStatus.preparing),
        ('advance', '1', OrderStatus.onTheWay),
      ]);

      await tapText(tester, 'سلّم بكود العميل');
      expect(isEnabled(tester, 'أكّد التسليم'), isFalse);
      await tester.enterText(
        find.descendant(
          of: find.byType(SixDigitField),
          matching: find.byType(TextField),
        ),
        '٠١٢٣٤٥',
      );
      await tester.pump();
      app.orders.actionError = 'الكود مش صحيح';
      await tapText(tester, 'أكّد التسليم');
      expect(find.text('الكود مش صحيح'), findsOneWidget);

      app.orders
        ..actionError = null
        ..onAction = (_) => app.orders.change(
          () =>
              app.orders.mine = {'1': accepted(status: OrderStatus.delivered)},
        );
      await tapText(tester, 'أكّد التسليم');
      expect(app.orders.actions.last, ('deliver', '1', '012345'));
      expect(find.text('الطلب اتسلّم'), findsOneWidget);
      expect(find.text('سلّم بكود العميل'), findsNothing);
      await endToast(tester);
    });

    testWidgets('a buy order waits for its bill', (tester) async {
      const leave = 'اشتريت كله، رايح للعميل';
      await openOrder(
        tester,
        accepted(type: OrderType.buy, status: OrderStatus.preparing),
      );
      expect(isEnabled(tester, leave), isFalse);

      await tapText(tester, 'اكتب الحساب');
      expect(isEnabled(tester, 'تأكيد الفاتورة'), isFalse);
      await tapText(tester, 'صوّر الفاتورة');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.actions, isEmpty);
      await tester.enterText(find.byType(TextField), '٢٥٠.٥');
      await tester.pumpAndSettle();
      expect(find.text('أكتر من ميزانية العميل'), findsOneWidget);
      app.orders
        ..billAnswer = BillStatus.overBudget
        ..onAction = (_) => app.orders.change(
          () => app.orders.mine = {
            '1': accepted(
              type: OrderType.buy,
              status: OrderStatus.preparing,
              itemsTotal: 25050,
              billStatus: BillStatus.overBudget,
            ),
          },
        );
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.actions, [('bill', '1', 25050)]);
      expect(find.text('الحساب زاد عن الميزانية'), findsOneWidget);
      expect(isEnabled(tester, leave), isFalse);

      // The customer approves on their phone.
      app.orders.change(
        () => app.orders.mine = {
          '1': accepted(
            type: OrderType.buy,
            status: OrderStatus.preparing,
            itemsTotal: 25050,
            billStatus: BillStatus.approved,
          ),
        },
      );
      await tester.pumpAndSettle();
      expect(isEnabled(tester, leave), isTrue);
      expect(find.text('عدّل الحساب'), findsNothing);
      await endToast(tester);
    });

    testWidgets('another item waits for the customer', (tester) async {
      await openOrder(
        tester,
        accepted(type: OrderType.buy, status: OrderStatus.preparing),
      );
      await tapText(tester, 'اقترح بديل');
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'فينو');
      await tester.enterText(fields.at(1), '0');
      await tapText(tester, 'ابعت للعميل');
      expect(app.orders.actions, isEmpty);
      await tester.enterText(fields.at(1), '5');
      await tester.enterText(fields.at(2), '25');
      app.orders.onAction = (_) => app.orders.change(
        () => app.orders.mine = {
          '1': accepted(
            type: OrderType.buy,
            status: OrderStatus.preparing,
            itemChange: change,
          ),
        },
      );
      await tapText(tester, 'ابعت للعميل');
      final sent = app.orders.actions.single as ItemProposal;
      expect(
        (sent.orderId, sent.itemId, sent.name, sent.quantity, sent.price),
        ('1', '000', 'فينو', 5, 2500),
      );
      expect(sent.note, isNull);
      expect(find.text('مستنيين رد العميل'), findsOneWidget);
      // The item is still the old one, and nothing goes on.
      expect(find.textContaining('عيش ×'), findsOneWidget);
      expect(find.text('اكتب الحساب'), findsNothing);
      expect(find.text('اقترح بديل'), findsNothing);
      await endToast(tester);

      await tapText(tester, 'اسحب الاقتراح');
      expect(app.orders.actions.last, ('withdraw', '1', 'c1'));
      await endToast(tester);
    });

    testWidgets('a cancelled order has no buttons', (tester) async {
      await openOrder(tester, accepted());
      app.orders.change(
        () => app.orders.mine = {'1': accepted(status: OrderStatus.cancelled)},
      );
      await tester.pumpAndSettle();
      expect(find.text('الطلب اتلغى'), findsOneWidget);
      expect(find.byType(CustomButton), findsNothing);
    });
  });

  group('reading', () {
    test('an available order', () {
      final order = AvailableOrderDto.fromMap('o1', {
        'number': 7,
        'type': 'buy',
        'createdAt': Timestamp.fromMillisecondsSinceEpoch(0),
        'title': 'الفرن',
        'pickupLocation': const GeoPoint(30.46, 31.18),
        'shops': [
          {'name': 'الفرن', 'address': 'السوق'},
          'x',
        ],
        'itemCount': 3,
        'budget': 20000,
        'deliveryFee': 4000,
        'outstandingFee': 2500,
        'distanceMeters': 8000,
      })!;
      expect(order.outstandingFee, 2500);
      expect(order.pickup?.latitude, 30.46);
      expect(order.shops.single.address, 'السوق');
      expect((order.itemCount, order.distanceMeters), (3, 8000));
      expect(AvailableOrderDto.fromMap('o1', {'number': 1}), isNull);
    });

    test('an accepted order with its change', () {
      final data = {
        'number': 7,
        'type': 'buy',
        'status': 'preparing',
        'customerName': 'منى',
        'customerPhone': '00201001234567',
        'deliveryLocation': const GeoPoint(30.47, 31.25),
        'shops': [
          {
            'name': 'الفرن',
            'address': 'السوق',
            'location': const GeoPoint(30.46, 31.18),
          },
          {'name': 'البقال', 'address': 'المحطة'},
        ],
        'billStatus': 'objected',
        'itemChange': {
          'id': 'c1',
          'oldName': 'عيش',
          'name': 'فينو',
          'quantity': 5,
          'price': 2500,
          'status': 'pending',
        },
      };
      final order = DriverOrderDto.fromMap('o1', data)!;
      expect(order.billStatus, BillStatus.objected);
      expect(order.itemChange?.price, 2500);
      expect(order.customerPhone, '00201001234567');
      expect(order.delivery?.longitude, 31.25);
      expect(order.shops.first.position?.latitude, 30.46);
      expect(order.shops.last.position, isNull);
      expect(order.hasPendingChange, isTrue);
      expect(
        DriverOrderDto.fromMap('o1', {...data, 'status': 'searching'}),
        isNull,
      );
    });

    test('the reasons of the server are clear', () {
      String messageOf(Map<String, Object> details) => toCallableError<void>(
        FirebaseFunctionsException(
          message: 'x',
          code: 'failed-precondition',
          details: details,
        ),
      ).messageError;
      expect(messageOf({'reason': 'order-taken'}), contains('سواق تاني'));
      expect(
        messageOf({'reason': 'wrong-code', 'attemptsLeft': 3}),
        contains('3'),
      );
    });

    test('distances', () {
      expect(near.metersTo(near), 0);
      expect(near.metersTo(far), closeTo(8040, 60));
      expect(formatDistance(430), contains('450'));
      expect(formatDistance(8040), contains('8.0'));
    });
  });
}
