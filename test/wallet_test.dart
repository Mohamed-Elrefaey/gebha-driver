import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/errands/presentation/view/screens/errand_screen.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/order_screen.dart';
import 'package:gebha_driver/features/wallet/data/model/ledger_entry_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/wallet_dto.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/statement_period.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/frozen_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/settlement_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/statement_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_wallet.dart';
import 'fakes.dart';

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  Future<void> openWallet(
    WidgetTester tester, {
    ThemeMode? theme,
    Locale language = LocaleCubit.arabic,
  }) async {
    await app.open(
      tester,
      access: AccountAccess.driver,
      theme: theme ?? ThemeMode.light,
      language: language,
    );
    await tapText(tester, texts.tabWallet);
  }

  Future<void> openStatement(WidgetTester tester) async {
    await openWallet(tester);
    await tester.scrollUntilVisible(
      find.text('كشف الحساب'),
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tapText(tester, 'كشف الحساب');
  }

  testWidgets('the wallet shows what the driver owes and the totals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.wallet
      ..wallet = const Success(
        Wallet(balance: -15050, earned: 7000, commission: 500, cash: 21550),
      )
      ..entries = [
        for (var i = 1; i <= 7; i++)
          orderEntry(
            '$i',
            number: i,
            at: DateTime.now().subtract(Duration(minutes: i)),
          ),
      ];
    await openWallet(tester);

    expect(find.text('عليك للشركة'), findsOneWidget);
    expect(find.text(formatPrice(15050)), findsOneWidget);
    expect(find.text(formatPrice(7000)), findsOneWidget);
    expect(find.text(formatPrice(500)), findsOneWidget);
    expect(find.text(formatPrice(21550)), findsOneWidget);
    expect(find.byType(LedgerEntryCard), findsNWidgets(5));
    expect(find.text('طلب ${ltr('#1')}'), findsOneWidget);
    expect(find.text('طلب ${ltr('#6')}'), findsNothing);
  });

  testWidgets('a credit, an even account and a pull to refresh', (
    tester,
  ) async {
    app.wallet.wallet = const Success(Wallet(balance: 3000));
    await openWallet(tester);
    expect(find.text('ليك عند الشركة'), findsOneWidget);
    expect(find.text(formatPrice(3000)), findsOneWidget);

    app.wallet.wallet = const Success(Wallet());
    await tester.fling(find.text('ليك عند الشركة'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('حسابك خالص'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('مفيش حركات لسه'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    expect(find.text('مفيش حركات لسه'), findsOneWidget);
  });

  testWidgets('the wallet loads with a skeleton and retries', (tester) async {
    app.wallet.wallet = null;
    await app.open(tester, access: AccountAccess.driver);
    await tester.tap(find.text('المحفظة'));
    await tester.pump();
    expect(find.byType(Skeleton), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    app.wallet.wallet = const AppError('فشل');
    await openWallet(tester);
    expect(find.text('فشل'), findsOneWidget);
    app.wallet.wallet = const Success(Wallet());
    await tapText(tester, 'جرّب تاني');
    expect(find.text('حسابك خالص'), findsOneWidget);
  });

  testWidgets('an entry opens its order or its errand', (tester) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.wallet.entries = [orderEntry('a', number: 4), errandEntry('b')];
    app.orders.mine['order-a'] = const DriverOrder(
      id: 'order-a',
      number: 4,
      type: OrderType.buy,
      status: OrderStatus.delivered,
    );
    await openWallet(tester);

    await tapText(tester, 'طلب ${ltr('#4')}');
    expect(
      tester.widget<OrderScreen>(find.byType(OrderScreen)).orderId,
      'order-a',
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tapText(tester, 'مشوار');
    expect(
      tester.widget<ErrandScreen>(find.byType(ErrandScreen)).errandId,
      'errand-b',
    );
  });

  testWidgets('the statement groups by day and filters by period', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    app.wallet.entries = [
      orderEntry('a', number: 1, at: today.add(const Duration(seconds: 2))),
      errandEntry('b', at: today.add(const Duration(seconds: 1))),
      orderEntry('c', number: 3, at: DateTime(now.year - 1, 1, 15, 10)),
    ];
    await openStatement(tester);
    Finder inStatement(Finder finder) =>
        find.descendant(of: find.byType(StatementScreen), matching: finder);

    expect(inStatement(find.byType(LedgerEntryCard)), findsNWidgets(3));
    // One heading for the two of today.
    expect(inStatement(find.text('النهاردة')), findsNWidgets(2));
    expect(inStatement(find.text(ltr('15/1/${now.year - 1}'))), findsOneWidget);

    for (final (label, period) in [
      ('الشهر ده', StatementPeriod.month),
      ('الأسبوع ده', StatementPeriod.week),
      ('النهاردة', StatementPeriod.today),
    ]) {
      await tester.tap(find.widgetWithText(ChoiceChip, label));
      await tester.pumpAndSettle();
      expect(app.wallet.asked.last, period.startAt(now), reason: label);
      expect(inStatement(find.byType(LedgerEntryCard)), findsNWidgets(2));
    }
    await tester.tap(find.widgetWithText(ChoiceChip, 'الكل'));
    await tester.pumpAndSettle();
    expect(app.wallet.asked.last, isNull);
    expect(inStatement(find.byType(LedgerEntryCard)), findsNWidgets(3));
  });

  testWidgets('the statement reads more pages on scroll and retries', (
    tester,
  ) async {
    final now = DateTime.now();
    app.wallet
      ..entries = [
        for (var i = 1; i <= 45; i++)
          orderEntry(
            '$i',
            number: i,
            at: now.subtract(Duration(minutes: i)),
          ),
      ]
      ..moreError = 'النت فصل';
    await openStatement(tester);
    final list = find.descendant(
      of: find.byType(StatementScreen),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    Future<void> scrollTo(String text) async {
      await tester.scrollUntilVisible(
        find.text(text),
        400,
        scrollable: list,
        maxScrolls: 200,
      );
      await tester.pumpAndSettle();
    }

    await scrollTo('النت فصل');
    app.wallet.moreError = null;
    await tapText(tester, 'جرّب تاني');
    await scrollTo('طلب ${ltr('#45')}');
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty or failed statement says so', (tester) async {
    await openStatement(tester);
    expect(find.text('مفيش حركات في المدة دي'), findsOneWidget);

    app.wallet.ledgerError = 'فشل';
    await tester.tap(find.widgetWithText(ChoiceChip, 'النهاردة'));
    await tester.pumpAndSettle();
    expect(find.text('فشل'), findsOneWidget);
    app.wallet.ledgerError = null;
    await tapText(tester, 'جرّب تاني');
    expect(find.text('مفيش حركات في المدة دي'), findsOneWidget);
  });

  for (final (theme, language) in screenVariants) {
    testWidgets(
      'wallet and statement fit 320 px, large text, ${theme.name} $language',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        app.wallet
          ..wallet = const Success(
            Wallet(
              balance: -123456750,
              earned: 123456700,
              commission: 123456700,
              cash: 123456700,
            ),
          )
          ..entries = [
            errandEntry('a', title: 'استلام ورق من الشهر العقاري في بنها'),
            settlementEntry(
              's',
              amount: 123456700,
              reference: 'INSTAPAY-${'1234567890' * 8}',
            ),
            orderEntry('b', number: 123456),
          ]
          ..frozen = [
            frozenEntry('b', reason: 'العميل قال إن الطلب ناقص ' * 8),
          ];
        await openWallet(tester, theme: theme, language: language);
        // To the end of the wallet, where the button clears the tab bar.
        for (var i = 0; i < 40; i++) {
          await tester.dragFrom(const Offset(160, 350), const Offset(0, -300));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(texts.statement));
        await tester.pumpAndSettle();
        expect(find.byType(StatementScreen), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          await tester.dragFrom(const Offset(160, 450), const Offset(0, -300));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));

        app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.frozen);
        await tester.pumpAndSettle();
        expect(find.byType(FrozenScreen), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          await tester.dragFrom(const Offset(160, 450), const Offset(0, -300));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);

        app.wallet.settled['s'] = [orderEntry('b', number: 123456)];
        app.navigation.navigatorKey.currentState!.pushNamed(
          AppRoutes.settlement,
          arguments: app.wallet.entries[1],
        );
        await tester.pumpAndSettle();
        expect(find.byType(SettlementScreen), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          await tester.dragFrom(const Offset(160, 450), const Offset(0, -300));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a correction says for whom and why, and opens nothing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.wallet.entries = [
      correctionEntry('c1', amount: 5000, reason: 'تمن ناقص'),
      correctionEntry('c2', amount: -700, reason: 'اتحسب مرتين'),
    ];
    await openStatement(tester);
    Finder inStatement(Finder finder) =>
        find.descendant(of: find.byType(StatementScreen), matching: finder);

    for (final text in [
      'لصالحك: اتضاف لرصيدك ${formatPrice(5000)}',
      'سبب التصحيح: تمن ناقص',
      'عليك: اتخصم من رصيدك ${formatPrice(700)}',
      'سبب التصحيح: اتحسب مرتين',
    ]) {
      expect(inStatement(find.text(text)), findsOneWidget, reason: text);
    }
    expect(inStatement(find.text('تصحيح في الرصيد')), findsNWidgets(2));
    expect(inStatement(find.text('مستحقاتك')), findsNothing);

    await tester.tap(inStatement(find.text('تصحيح في الرصيد')).first);
    await tester.pumpAndSettle();
    expect(find.byType(StatementScreen), findsOneWidget);
  });

  testWidgets('a frozen correction is listed with why it is frozen', (
    tester,
  ) async {
    app.wallet.frozen = [
      correctionEntry('c', reason: null, frozenReason: 'بنراجعها'),
    ];
    await openWallet(tester);
    app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.frozen);
    await tester.pumpAndSettle();
    Finder inFrozen(Finder finder) =>
        find.descendant(of: find.byType(FrozenScreen), matching: finder);
    expect(inFrozen(find.text('تصحيح في الرصيد')), findsOneWidget);
    expect(inFrozen(find.text('سبب التجميد: بنراجعها')), findsOneWidget);
    expect(inFrozen(find.textContaining('سبب التصحيح')), findsNothing);
  });

  test('a correction is read, and its frozen copy keeps the other reason', () {
    final at = Timestamp.fromDate(DateTime(2026, 12, 28, 10));
    final data = <String, dynamic>{
      'walletId': 'u',
      'type': 'correction',
      'amount': -700,
      'earned': 0,
      'commission': 0,
      'cash': 0,
      'reason': 'اتحسب مرتين',
      'createdAt': at,
    };
    final entry = LedgerEntryDto.fromMap('correction_1', data)!;
    expect(
      (entry.type, entry.amount, entry.reason),
      (LedgerType.correction, -700, 'اتحسب مرتين'),
    );

    final frozen = LedgerEntryDto.frozenFromMap('correction_1', {
      ...data,
      'status': 'frozen',
      'reason': 'بنراجعها',
    })!;
    expect((frozen.reason, frozen.frozenReason), (null, 'بنراجعها'));
    expect(LedgerEntryDto.fromMap('bad', {...data}..remove('amount')), isNull);
  });

  testWidgets('a settlement says who paid, and opens what it paid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.wallet.entries = [
      settlementEntry('s1', amount: 5000, reference: 'IP-1'),
      settlementEntry('s2', amount: -700, reference: 'IP-2'),
      settlementEntry('s3', amount: 0, reference: null),
    ];
    await openStatement(tester);
    Finder inStatement(Finder finder) =>
        find.descendant(of: find.byType(StatementScreen), matching: finder);

    for (final text in [
      'إنت دفعت للشركة ${formatPrice(5000)}',
      'الشركة دفعتلك ${formatPrice(700)}',
      'مكانش في فلوس مستحقة على حد',
      ltr('IP-1'),
      ltr('IP-2'),
    ]) {
      expect(inStatement(find.text(text)), findsOneWidget, reason: text);
    }
    expect(
      inStatement(find.text('من ${ltr('19/12/2026')} لـ ${ltr('25/12/2026')}')),
      findsNWidgets(3),
    );
    // The week with nothing to pay has no reference line.
    expect(inStatement(find.text('رقم العملية')), findsNWidgets(2));
    expect(inStatement(find.text('مستحقاتك')), findsNothing);

    final start = DateTime(2026, 12, 20);
    app.wallet
      ..settledError = 'فشل'
      ..settled['s1'] = [
        for (var i = 1; i <= 25; i++)
          orderEntry(
            '$i',
            number: i,
            at: start.add(Duration(minutes: i)),
          ),
      ]
      ..settled['s2'] = [correctionEntry('c', reason: null)];
    Finder inDetails(Finder finder) =>
        find.descendant(of: find.byType(SettlementScreen), matching: finder);
    await tester.tap(inStatement(find.text(ltr('IP-1'))));
    await tester.pumpAndSettle();
    expect(inDetails(find.text(ltr('IP-1'))), findsOneWidget);
    // It is already open here.
    expect(inDetails(find.text('شوف حركات التسوية')), findsNothing);
    expect(inDetails(find.text('فشل')), findsOneWidget);
    app.wallet.settledError = null;
    await tapText(tester, 'جرّب تاني');
    expect(inDetails(find.text('طلب ${ltr('#1')}')), findsOneWidget);

    // The second page comes on scroll.
    await tester.scrollUntilVisible(
      inDetails(find.text('طلب ${ltr('#25')}')),
      500,
      scrollable: inDetails(find.byType(Scrollable)).first,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(inStatement(find.text(ltr('IP-2'))));
    await tester.pumpAndSettle();
    expect(inDetails(find.text('تصحيح في الرصيد')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(inStatement(find.text('مكانش في فلوس مستحقة على حد')));
    await tester.pumpAndSettle();
    expect(inDetails(find.text('مفيش حركات في التسوية دي')), findsOneWidget);
  });

  testWidgets('frozen jobs show even when they add up to nothing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.wallet
      ..entries = [orderEntry('a', number: 9)]
      ..frozen = [frozenEntry('a')];
    await openWallet(tester);

    expect(find.text('في حركات متجمّدة'), findsOneWidget);
    expect(find.textContaining('متجمّدين'), findsNothing);
    // The newest entry is marked too.
    expect(find.text('متجمّد'), findsOneWidget);
    expect(find.text('السبب: العميل اشتكى'), findsOneWidget);

    await tapText(tester, 'في حركات متجمّدة');
    Finder inFrozen(Finder finder) =>
        find.descendant(of: find.byType(FrozenScreen), matching: finder);
    expect(inFrozen(find.text('السبب: العميل اشتكى')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tapText(tester, 'كشف الحساب');
    expect(
      find.descendant(
        of: find.byType(StatementScreen),
        matching: find.text('متجمّد'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the frozen part says whose it is; none hides it', (
    tester,
  ) async {
    app.wallet.wallet = const Success(Wallet(balance: -900, frozen: -400));
    await openWallet(tester);
    expect(find.text('في حركات متجمّدة'), findsNothing);

    app.wallet.frozen = [frozenEntry('a')];
    await tester.fling(find.text('عليك للشركة'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(
      find.text('من رصيدك ${formatPrice(400)} عليك متجمّدين.'),
      findsOneWidget,
    );
  });

  test('settlements and frozen jobs are read', () {
    final at = Timestamp.fromDate(DateTime(2026, 12, 28));
    final data = <String, dynamic>{
      'type': 'settlement',
      'walletId': 'u',
      'settlementId': 'u_2026-12-19_1',
      'weekStart': '2026-12-19',
      'paymentReference': 'IP-1',
      'amount': -700,
      'createdAt': at,
    };
    final settlement = LedgerEntryDto.fromMap('s', data)!;
    expect(settlement.type, LedgerType.settlement);
    expect(settlement.weekStart, DateTime(2026, 12, 19));
    expect(settlement.paymentReference, 'IP-1');
    expect(settlement.amount, -700);
    for (final bad in <Map<String, dynamic>>[
      {...data, 'weekStart': '19/12/2026'},
      {...data, 'settlementId': ''},
      {...data}..remove('amount'),
    ]) {
      expect(LedgerEntryDto.fromMap('bad', bad), isNull, reason: '$bad');
    }
    final nothing = LedgerEntryDto.fromMap(
      's',
      {...data, 'amount': 0}..remove('paymentReference'),
    )!;
    expect(nothing.paymentReference, isNull);
    expect(LedgerEntryDto.frozenFromMap('s', data), isNull);

    final job = <String, dynamic>{
      'type': 'errand',
      'errandId': 'e1',
      'title': 'مشوار',
      'amount': 0,
      'earned': 0,
      'commission': 0,
      'cash': 0,
      'createdAt': at,
      'status': 'frozen',
      'reason': 'شكوى',
      'frozenAt': at,
    };
    final frozen = LedgerEntryDto.frozenFromMap('job_errand_e1', job)!;
    expect(frozen.frozenReason, 'شكوى');
    expect(frozen.frozenAt, at.toDate());
    expect(
      LedgerEntryDto.frozenFromMap(
        'x',
        {...job}..remove('reason'),
      )!.frozenReason,
      '',
    );
    expect(WalletDto.fromMap({'frozen': -5}).frozen, -5);
  });

  test('a negative amount keeps one sign', () {
    expect(typedPrice(-2050), '-20.50');
    expect(typedPrice(-50), '-0.50');
    expect(typedPrice(-20000), '-200');
    expect(typedPrice(2050), '20.50');
  });

  test('a period starts at midnight, the week on Saturday', () {
    // A Tuesday.
    final now = DateTime(2026, 12, 29, 15);
    expect(StatementPeriod.today.startAt(now), DateTime(2026, 12, 29));
    expect(StatementPeriod.week.startAt(now), DateTime(2026, 12, 26));
    expect(StatementPeriod.month.startAt(now), DateTime(2026, 12));
    expect(StatementPeriod.all.startAt(now), isNull);
    expect(
      StatementPeriod.week.startAt(DateTime(2027, 1, 1)),
      DateTime(2026, 12, 26),
    );
    expect(
      StatementPeriod.week.startAt(DateTime(2026, 12, 26)),
      DateTime(2026, 12, 26),
    );
  });

  test('the wallet is read, and a missing one is all zero', () {
    final zero = WalletDto.fromMap(null);
    expect(
      [zero.balance, zero.earned, zero.commission, zero.cash],
      [0, 0, 0, 0],
    );
    final wallet = WalletDto.fromMap({
      'balance': -100,
      'earned': 300,
      'commission': 0,
      'cash': 400,
    });
    expect(wallet.balance, -100);
    expect(wallet.cash, 400);
    expect(() => WalletDto.fromMap({'balance': 'x'}), throwsFormatException);
  });

  test('entries are read and unreadable ones skipped', () {
    final at = DateTime(2026, 12, 28, 10);
    final data = <String, dynamic>{
      'walletId': 'u',
      'type': 'order',
      'amount': -175,
      'earned': 25,
      'commission': 0,
      'cash': 200,
      'orderId': 'o1',
      'orderNumber': 7,
      'createdAt': Timestamp.fromDate(at),
    };
    final order = LedgerEntryDto.fromMap('l1', data)!;
    expect(order.type, LedgerType.order);
    expect(order.sourceId, 'o1');
    expect(order.orderNumber, 7);
    expect(order.amount, -175);
    expect(order.createdAt, at);

    final errand = LedgerEntryDto.fromMap('l2', {
      ...data,
      'type': 'errand',
      'errandId': 'e1',
      'title': 'مشوار',
    })!;
    expect(errand.sourceId, 'e1');
    expect(errand.title, 'مشوار');

    for (final bad in <Map<String, dynamic>>[
      {...data, 'type': 'cashback'},
      {...data, 'type': 'errand'},
      {...data, 'orderId': ''},
      {...data, 'orderNumber': '7'},
      {...data, 'cash': 1.5},
      {...data}..remove('createdAt'),
    ]) {
      expect(LedgerEntryDto.fromMap('bad', bad), isNull, reason: '$bad');
    }
  });
}
