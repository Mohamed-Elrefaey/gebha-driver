import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/six_digit_field.dart';
import 'package:gebha_driver/features/orders/data/model/driver_order_dto.dart';
import 'package:gebha_driver/features/orders/domain/entities/code_check.dart';
import 'package:gebha_driver/features/orders/domain/entities/bill_request.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'orders_test.dart' show accepted;

DriverOrder buying({String? billPhoto, BillStatus? billStatus}) => DriverOrder(
  id: '1',
  number: 1,
  type: OrderType.buy,
  status: OrderStatus.preparing,
  itemsTotal: billPhoto == null ? null : 10000,
  billStatus: billStatus ?? (billPhoto == null ? null : BillStatus.open),
  billPhoto: billPhoto,
);

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(() async {
    AppToast.hide();
    await serviceLocator.reset();
  });

  Future<void> open(
    WidgetTester tester,
    String route,
    DriverOrder order, {
    ThemeMode theme = ThemeMode.light,
    Locale language = LocaleCubit.arabic,
    int? shopIndex,
  }) async {
    app.orders.mine = {'1': order};
    await app.open(
      tester,
      access: AccountAccess.driver,
      theme: theme,
      language: language,
    );
    app.navigation.navigatorKey.currentState!.pushNamed(
      route,
      arguments: route == AppRoutes.orderBill
          ? BillRequest('1', shopIndex: shopIndex)
          : '1',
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

  Future<void> endToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  Future<void> typeAmount(WidgetTester tester, String amount) async {
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), amount);
    await tester.pumpAndSettle();
  }

  group('the bill', () {
    testWidgets('is not sent without a photo', (tester) async {
      await open(tester, AppRoutes.orderBill, buying());
      await typeAmount(tester, '100');
      expect(isEnabled(tester, 'تأكيد الفاتورة'), isFalse);

      // The driver goes back from the camera.
      app.orders.photo = null;
      await tapText(tester, 'صوّر الفاتورة');
      expect(isEnabled(tester, 'تأكيد الفاتورة'), isFalse);
      expect(app.orders.actions, isEmpty);
    });

    testWidgets('is uploaded with progress, then sent with its path', (
      tester,
    ) async {
      await open(tester, AppRoutes.orderBill, buying());
      await tapText(tester, 'صوّر الفاتورة');
      expect(find.text('استبدال الصورة'), findsOneWidget);
      expect(app.orders.uploads, isEmpty);
      await typeAmount(tester, '165');

      final gate = app.orders.uploadGate = Completer<void>();
      await tester.ensureVisible(find.text('تأكيد الفاتورة'));
      await tester.tap(find.text('تأكيد الفاتورة'));
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.textContaining('50%'), findsOneWidget);
      expect(app.orders.actions, isEmpty);
      gate.complete();
      await tester.pumpAndSettle();
      expect(app.orders.actions, [('bill', '1', 16500)]);
      expect(app.orders.billPhotos, ['orders/1/bill/0.jpg']);
      await endToast(tester);
    });

    testWidgets('a lost upload is retried without a new photo', (tester) async {
      await open(tester, AppRoutes.orderBill, buying());
      await tapText(tester, 'صوّر الفاتورة');
      await typeAmount(tester, '100');
      app.orders.uploadError = 'مفيش اتصال';
      await tapText(tester, 'تأكيد الفاتورة');
      expect(find.text('مفيش اتصال'), findsOneWidget);
      expect(app.orders.actions, isEmpty);

      // The camera is not asked again.
      app.orders
        ..photo = null
        ..uploadError = null;
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.uploads.map((upload) => upload.$1), [
        'photo.jpg',
        'photo.jpg',
      ]);
      expect(app.orders.billPhotos, ['orders/1/bill/1.jpg']);
      await endToast(tester);
    });

    testWidgets('an uploaded photo is not uploaded twice', (tester) async {
      await open(tester, AppRoutes.orderBill, buying());
      await tapText(tester, 'صوّر الفاتورة');
      await typeAmount(tester, '100');
      app.orders.actionError = 'السيرفر اتأخر';
      await tapText(tester, 'تأكيد الفاتورة');
      await endToast(tester);
      app.orders.actionError = null;
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.uploads, hasLength(1));
      expect(app.orders.billPhotos.toSet(), {'orders/1/bill/0.jpg'});
      await endToast(tester);
    });

    testWidgets('correcting the amount keeps the saved photo', (tester) async {
      await open(
        tester,
        AppRoutes.orderBill,
        buying(billPhoto: 'orders/1/bill/old.jpg'),
      );
      await typeAmount(tester, '90');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.uploads, isEmpty);
      expect(app.orders.billPhotos, ['orders/1/bill/old.jpg']);
      await endToast(tester);
    });

    testWidgets('after an objection needs another amount or photo', (
      tester,
    ) async {
      final refused = toCallableError<void>(
        FirebaseFunctionsException(
          code: 'failed-precondition',
          message: '',
          details: {'reason': 'bill-objected'},
        ),
      ).messageError;
      expect(
        refused,
        'العميل اعترض على الفاتورة دي، عدّل المبلغ أو صوّر الفاتورة تاني',
      );
      const old = 'orders/1/bill/old.jpg';
      await open(
        tester,
        AppRoutes.orderBill,
        buying(billPhoto: old, billStatus: BillStatus.objected),
      );

      // The same bill again: refused once, and not sent again by itself.
      app.orders.actionError = refused;
      await typeAmount(tester, '100');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(find.text(refused), findsOneWidget);
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(app.orders.actions, [('bill', '1', 10000)]);
      expect(app.orders.billPhotos, [old]);

      // Another amount is sent with the saved photo.
      await typeAmount(tester, '90');
      await tapText(tester, 'تأكيد الفاتورة');
      await endToast(tester);
      expect(app.orders.actions.last, ('bill', '1', 9000));
      expect(app.orders.billPhotos.last, old);

      // The same amount is sent with a new photo.
      app.orders.actionError = null;
      await tapText(tester, 'صوّر فاتورة تانية');
      await typeAmount(tester, '100');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.actions.last, ('bill', '1', 10000));
      expect(app.orders.billPhotos.last, 'orders/1/bill/0.jpg');
      expect(app.orders.actions, hasLength(3));
      await endToast(tester);
    });

    testWidgets('shows the photo Android kept', (tester) async {
      app.orders.lostPhoto = 'lost.jpg';
      await open(tester, AppRoutes.orderBill, buying());
      await typeAmount(tester, '100');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.uploads.single.$1, 'lost.jpg');
      await endToast(tester);
    });
  });

  group('the bills of a pickup order', () {
    Map<String, Object?> data({int? pharmacy, int? market, String? bill}) => {
      'type': 'pickup',
      'status': 'preparing',
      'number': 1,
      'storeName': 'الفرن، الصيدلية، العطار',
      'costMode': 'unknown',
      'needsBill': true,
      'description': 'لتطبيق قديم',
      'pickupPhoto': 'orders/1/pickup/a.jpg',
      'billStatus': ?bill,
      'shops': [
        {
          'name': 'الفرن',
          'address': 'السوق',
          'costMode': 'known',
          'itemsTotal': 12000,
          'description': 'عيش',
        },
        {
          'name': 'الصيدلية',
          'address': 'المحطة',
          'costMode': 'unknown',
          'itemsTotal': ?pharmacy,
          if (pharmacy != null) 'billPhoto': 'orders/1/bill/old.jpg',
        },
        {
          'name': 'العطار',
          'address': 'الفلل',
          'costMode': 'unknown',
          'itemsTotal': ?market,
          if (market != null) 'billPhoto': 'orders/1/bill/old2.jpg',
        },
        {'name': 'المكتبة', 'address': 'الفلل', 'costMode': 'paid'},
      ],
    };
    DriverOrder order({int? pharmacy, int? market, String? bill}) =>
        DriverOrderDto.fromMap(
          '1',
          data(pharmacy: pharmacy, market: market, bill: bill),
        )!;

    testWidgets('each shop shows what to take and to pay', (tester) async {
      await open(tester, AppRoutes.order, order());
      expect(find.text('عيش'), findsOneWidget);
      expect(find.textContaining('120\u2069'), findsOneWidget);
      expect(find.text('مش معروف'), findsNWidgets(2));
      expect(find.text('الحساب مدفوع، متدفعش حاجة للمحل'), findsOneWidget);
      // These are for older apps.
      expect(find.text('لتطبيق قديم'), findsNothing);
      // Only the two shops whose cost nobody knew.
      expect(find.text('صوّر الفاتورة'), findsNWidgets(2));
      // The others can still ask for money.
      expect(find.text('إضافة حساب'), findsNWidgets(2));
      expect(isEnabled(tester, 'استلمت الأوردر، رايح للعميل'), isFalse);
    });

    testWidgets('are sent shop by shop', (tester) async {
      app.orders.billAnswer = BillStatus.partial;
      await open(tester, AppRoutes.order, order());
      await tapText(tester, 'صوّر فاتورة الصيدلية');
      expect(find.text('الصيدلية'), findsOneWidget);
      await tapText(tester, 'صوّر الفاتورة');
      await typeAmount(tester, '30');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.actions, [('bill', '1', 3000)]);
      expect(app.orders.billShops, [1]);
      expect(find.text('الفاتورة اتحفظت، فاضل باقي المحلات'), findsOneWidget);
      await endToast(tester);

      app.orders.change(
        () => app.orders.mine = {'1': order(pharmacy: 3000, bill: 'partial')},
      );
      await tester.pumpAndSettle();
      expect(find.text('لسه فيه محل من غير فاتورة'), findsOneWidget);
      expect(find.text('صوّر فاتورة العطار'), findsOneWidget);
    });

    testWidgets('let the order leave once they are complete', (tester) async {
      final complete = order(pharmacy: 3000, market: 1500, bill: 'open');
      expect(complete.nextBill, isNull);
      await open(tester, AppRoutes.order, complete);
      expect(isEnabled(tester, 'استلمت الأوردر، رايح للعميل'), isTrue);
      // Each one can be corrected from its card.
      expect(find.text('عدّل الحساب'), findsNWidgets(2));
    });

    testWidgets('a corrected one keeps the photo of its shop', (tester) async {
      await open(
        tester,
        AppRoutes.orderBill,
        order(pharmacy: 3000, market: 1500, bill: 'open'),
        shopIndex: 1,
      );
      await typeAmount(tester, '25');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.billPhotos, ['orders/1/bill/old.jpg']);
      expect(app.orders.billShops, [1]);
      await endToast(tester);
    });

    testWidgets('a shop that was paid asks for money', (tester) async {
      DriverOrder paid({int? amount}) => DriverOrderDto.fromMap('1', {
        'type': 'pickup',
        'status': 'preparing',
        'number': 1,
        'storeName': 'المكتبة',
        'costMode': 'paid',
        'deliveryFee': 3100,
        'total': 3100 + (amount ?? 0),
        if (amount != null) ...{
          'itemsTotal': amount,
          'billStatus': 'open',
          'billPhoto': 'orders/1/bill/0.jpg',
        },
      })!;
      await open(tester, AppRoutes.order, paid());
      expect(find.text('الحساب مدفوع، متدفعش حاجة للمحل'), findsOneWidget);
      // It can leave without a bill.
      expect(isEnabled(tester, 'استلمت الأوردر، رايح للعميل'), isTrue);
      await tapText(tester, 'إضافة حساب');
      await tapText(tester, 'صوّر الفاتورة');
      await typeAmount(tester, '45');
      await tapText(tester, 'تأكيد الفاتورة');
      expect(app.orders.actions, [('bill', '1', 4500)]);
      expect(app.orders.billShops, [null]);
      await endToast(tester);

      app.orders.change(() => app.orders.mine = {'1': paid(amount: 4500)});
      await tester.pumpAndSettle();
      expect(find.text('الحساب مدفوع، متدفعش حاجة للمحل'), findsNothing);
      expect(find.textContaining('76\u2069'), findsOneWidget);
      expect(find.text('عدّل الحساب'), findsOneWidget);
    });

    test('an order from before them needs none', () {
      final old = DriverOrderDto.fromMap('1', {
        ...data(),
        'needsBill': null,
        'shops': null,
      })!;
      expect(old.billAllowsDelivery, isTrue);
    });
  });

  group('the delivery proof', () {
    final onTheWay = accepted(status: OrderStatus.onTheWay);

    testWidgets('is uploaded and added, and the screen stays', (tester) async {
      await open(tester, AppRoutes.confirmDelivery, onTheWay);
      await tapText(tester, 'صوّر إثبات التسليم (اختياري)');
      expect(app.orders.actions, [('proof', '1', 'orders/1/proof/0.jpg')]);
      expect(find.text('صورة الإثبات اتضافت للطلب'), findsOneWidget);
      expect(find.byType(SixDigitField), findsOneWidget);
    });

    testWidgets('retries adding without uploading again', (tester) async {
      await open(tester, AppRoutes.confirmDelivery, onTheWay);
      app.orders.actionError = 'مقدرناش نضيف';
      await tapText(tester, 'صوّر إثبات التسليم (اختياري)');
      expect(find.text('مقدرناش نضيف'), findsOneWidget);
      app.orders.actionError = null;
      await tapText(tester, 'جرّب تاني');
      expect(app.orders.uploads, hasLength(1));
      expect(find.text('صورة الإثبات اتضافت للطلب'), findsOneWidget);
    });

    testWidgets('a kept photo waits for the driver to send it', (tester) async {
      app.orders.lostPhoto = 'lost.jpg';
      await open(tester, AppRoutes.confirmDelivery, onTheWay);
      expect(app.orders.uploads, isEmpty);
      await tapText(tester, 'ارفع الصورة');
      expect(app.orders.uploads.single.$1, 'lost.jpg');
    });
  });

  group('the code', () {
    Future<void> enter(WidgetTester tester) async {
      final field = find.descendant(
        of: find.byType(SixDigitField),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, '123456');
      await tester.pump();
      await tapText(tester, 'أكّد التسليم');
    }

    testWidgets('shows the tries left, locks and reaches the support', (
      tester,
    ) async {
      await open(
        tester,
        AppRoutes.confirmDelivery,
        accepted(status: OrderStatus.onTheWay),
      );
      app.orders.codeAnswer = const CodeRefused(3);
      await enter(tester);
      expect(find.text('الكود مش صحيح، فاضل لك 3 محاولات'), findsOneWidget);
      expect(find.text('بلّغ الدعم'), findsNothing);

      app.orders.codeAnswer = const CodeRefused(0);
      await tapText(tester, 'أكّد التسليم');
      expect(find.text('الكود اتقفل'), findsOneWidget);
      expect(find.text('أكّد التسليم'), findsNothing);
      expect(
        tester.widget<SixDigitField>(find.byType(SixDigitField)).enabled,
        isFalse,
      );

      await tapText(tester, 'بلّغ الدعم');
      expect(app.orders.actions.last, ('support', '1'));
      expect(isEnabled(tester, 'بلّغ الدعم'), isFalse);
      await endToast(tester);
    });
  });

  test('the order keeps the path of its bill', () {
    final order = DriverOrderDto.fromMap('1', {
      'type': 'buy',
      'status': 'preparing',
      'number': 1,
      'billPhoto': 'orders/1/bill/a.jpg',
    });
    expect(order!.billPhoto, 'orders/1/bill/a.jpg');
  });

  test('a missing photo sends the driver to the bill screen', () {
    final error = toCallableError<void>(
      FirebaseFunctionsException(
        code: 'failed-precondition',
        message: '',
        details: {'reason': 'photo-missing'},
      ),
    );
    expect(error.messageError, contains('عدّل الحساب'));
  });

  for (final (theme, language) in screenVariants) {
    testWidgets(
      'the photo screens fit a small screen, ${theme.name} $language',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // On a tall screen, because a button that is cut by the edge of the list
        // looks smaller than it is.
        Future<void> checkTapTargets() async {
          tester.view.physicalSize = const Size(320, 2000);
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          tester.view.physicalSize = const Size(320, 568);
          await tester.pumpAndSettle();
        }

        app.orders.uploadError = 'الصورة مااترفعتش، جرّب تاني ' * 3;
        await open(
          tester,
          AppRoutes.orderBill,
          buying(),
          theme: theme,
          language: language,
        );
        await tapText(tester, texts.billPhotoTake);
        await typeAmount(tester, '100');
        await tapText(tester, texts.confirmBill);
        expect(tester.takeException(), isNull);
        await checkTapTargets();

        final navigator = app.navigation.navigatorKey.currentState!..pop();
        app.orders.mine = {'1': accepted(status: OrderStatus.onTheWay)};
        navigator.pushNamed(AppRoutes.confirmDelivery, arguments: '1');
        await tester.pumpAndSettle();
        await tapText(tester, texts.deliveryProofTake);
        expect(tester.takeException(), isNull);
        app.orders.codeAnswer = const CodeRefused(0);
        await tester.ensureVisible(find.byType(SixDigitField));
        await tester.enterText(
          find.descendant(
            of: find.byType(SixDigitField),
            matching: find.byType(TextField),
          ),
          '123456',
        );
        await tester.pump();
        await tapText(tester, texts.confirmDelivery);
        expect(tester.takeException(), isNull);
        await checkTapTargets();
      },
    );
  }
}
