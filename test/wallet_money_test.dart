import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/cairo_time.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/wallet/data/model/earnings_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/ledger_entry_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/wallet_request_dto.dart';
import 'package:gebha_driver/features/wallet/data/model/wallet_settings_dto.dart';
import 'package:gebha_driver/features/wallet/data/repo/wallet_repo_imp.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings_period.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_data_source_interface.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/deposit_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/earnings_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_request_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/deposit_cubit.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_wallet.dart';
import 'fakes.dart';

/// Answers the streams with what Firestore throws before the rules are published.
class _RefusedSource implements WalletDataSource {
  static final _denied = FirebaseException(
    plugin: 'cloud_firestore',
    code: 'permission-denied',
  );

  @override
  Stream<WalletSettings> watchSettings() => Stream.error(_denied);

  @override
  Stream<List<WalletRequest>> watchRequests() => Stream.error(_denied);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FirebaseFunctionsException _refusal(Map<String, Object> details) =>
    FirebaseFunctionsException(message: 'x', code: 'x', details: details);

WalletRequest _request(
  String id,
  WalletRequestStatus status, {
  String? reviewNote,
}) => WalletRequest(
  id: id,
  amount: 12300,
  status: status,
  createdAt: DateTime(2026, 12, 20, 10),
  note: 'تحويل $id',
  reviewNote: reviewNote,
);

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> openHome(WidgetTester tester) async {
    useTallScreen(tester);
    await app.open(tester, access: AccountAccess.driver);
  }

  Future<void> push(WidgetTester tester, String route, [Object? argument]) {
    app.navigation.navigatorKey.currentState!.pushNamed(
      route,
      arguments: argument,
    );
    return tester.pumpAndSettle();
  }

  group('days in Cairo', () {
    test('a day follows winter and summer time', () {
      // Two hours ahead in winter, three in summer.
      expect(
        cairoDay(DateTime.utc(2026, 12, 30, 21, 59)),
        DateTime.utc(2026, 12, 30),
      );
      expect(
        cairoDay(DateTime.utc(2026, 12, 30, 22)),
        DateTime.utc(2026, 12, 31),
      );
      expect(cairoDay(DateTime.utc(2026, 7, 1, 21)), DateTime.utc(2026, 7, 2));
      expect(
        cairoDay(DateTime.utc(2026, 7, 1, 20, 59)),
        DateTime.utc(2026, 7, 1),
      );
      // The last hour of summer time is lived twice, on the same day.
      expect(
        cairoDay(DateTime.utc(2026, 10, 29, 21, 30)),
        DateTime.utc(2026, 10, 29),
      );
    });

    test('a day starts at midnight, or at one when summer time starts', () {
      for (final (day, start) in [
        (DateTime.utc(2026, 12, 31), DateTime.utc(2026, 12, 30, 22)),
        (DateTime.utc(2026, 7, 2), DateTime.utc(2026, 7, 1, 21)),
        (DateTime.utc(2026, 4, 24), DateTime.utc(2026, 4, 23, 22)),
        (DateTime.utc(2026, 4, 25), DateTime.utc(2026, 4, 24, 21)),
        (DateTime.utc(2026, 10, 29), DateTime.utc(2026, 10, 28, 21)),
        (DateTime.utc(2026, 10, 30), DateTime.utc(2026, 10, 29, 22)),
      ]) {
        expect(startOfCairoDay(day), start, reason: '$day');
      }
    });

    test('the periods, as the server reads them', () {
      (String, String) of(EarningsPeriod period, DateTime now) {
        final days = period.days(now);
        return (serverDay(days.from), serverDay(days.to));
      }

      // A Thursday in Cairo, still Wednesday in UTC.
      final now = DateTime.utc(2026, 12, 30, 23);
      expect(of(EarningsPeriod.today, now), ('2026-12-31', '2026-12-31'));
      expect(of(EarningsPeriod.week, now), ('2026-12-26', '2026-12-31'));
      expect(of(EarningsPeriod.month, now), ('2026-12-01', '2026-12-31'));
      expect(of(EarningsPeriod.year, now), ('2025-12-31', '2026-12-31'));
      final year = EarningsPeriod.year.days(now);
      expect(year.to.difference(year.from).inDays + 1, 366);
      // Saturday starts its own week, and Friday ends it.
      expect(of(EarningsPeriod.week, DateTime.utc(2026, 12, 26, 10)), (
        '2026-12-26',
        '2026-12-26',
      ));
      expect(of(EarningsPeriod.week, DateTime.utc(2027, 1, 1, 10)), (
        '2026-12-26',
        '2027-01-01',
      ));
    });
  });

  group('earnings', () {
    testWidgets('the totals and the jobs follow the period', (tester) async {
      final now = DateTime.now();
      app.wallet
        ..earnings = const Success(
          Earnings(
            orders: 12,
            errands: 3,
            deliveryFees: 30100,
            errandsTotal: 9200,
            commission: 2300,
            bonuses: 1400,
            net: 38400,
          ),
        )
        ..entries = [
          orderEntry('a', number: 1, at: now),
          bonusEntry('b', at: now),
          errandEntry('c', at: now),
          correctionEntry('d', at: now),
        ];
      await openHome(tester);
      await tapText(tester, 'المحفظة');
      await tapText(tester, 'أرباحك');

      Finder inEarnings(Finder finder) =>
          find.descendant(of: find.byType(EarningsScreen), matching: finder);
      for (final text in [
        ltr('12'),
        ltr('3'),
        for (final amount in [30100, 9200, 2300, 1400, 38400])
          formatPrice(amount),
      ]) {
        expect(inEarnings(find.text(text)), findsOneWidget, reason: text);
      }
      // Only jobs: no bonus or correction.
      expect(inEarnings(find.byType(LedgerEntryCard)), findsNWidgets(2));

      for (final (label, period) in [
        ('الأسبوع ده', EarningsPeriod.week),
        ('الشهر ده', EarningsPeriod.month),
        ('آخر سنة', EarningsPeriod.year),
        ('النهاردة', EarningsPeriod.today),
      ]) {
        await tester.tap(find.widgetWithText(ChoiceChip, label));
        await tester.pumpAndSettle();
        final days = period.days(DateTime.now());
        expect(app.wallet.askedDays.last, (days.from, days.to), reason: label);
        expect(app.wallet.asked.last, startOfCairoDay(days.from));
      }
    });

    testWidgets('it loads, fails, retries and can be empty', (tester) async {
      app.wallet.earnings = null;
      await openHome(tester);
      app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.earnings);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Skeleton), findsOneWidget);

      app.wallet.earnings = const AppError('فشل');
      await tester.tap(find.widgetWithText(ChoiceChip, 'الشهر ده'));
      await tester.pumpAndSettle();
      expect(find.text('فشل'), findsOneWidget);
      // The list does not wait for the totals.
      expect(find.text('مفيش شغل خلص في المدة دي'), findsOneWidget);

      app.wallet.earnings = const Success(Earnings(net: 700));
      await tapText(tester, 'جرّب تاني');
      expect(find.text(formatPrice(700)), findsOneWidget);
    });

    testWidgets('a page without a job still asks for the next', (tester) async {
      final now = DateTime.now();
      app.wallet
        ..pageSize = 2
        ..entries = [
          for (var i = 0; i < 4; i++)
            bonusEntry('b$i', at: now.subtract(Duration(milliseconds: i))),
          orderEntry(
            'a',
            number: 77,
            at: now.subtract(const Duration(milliseconds: 9)),
          ),
        ];
      await openHome(tester);
      await push(tester, AppRoutes.earnings);
      await tester.tap(find.widgetWithText(ChoiceChip, 'آخر سنة'));
      await tester.pumpAndSettle();
      expect(find.text('طلب ${ltr('#77')}'), findsOneWidget);
    });

    test('the answer is read, and a broken one is refused', () {
      final data = <String, dynamic>{
        'orders': 2,
        'errands': 1,
        'deliveryFees': 5000.0,
        'errandsTotal': 3000,
        'commission': 400,
        'bonuses': 100,
        'net': 7700,
      };
      final earnings = EarningsDto.fromMap(data);
      expect((earnings.deliveryFees, earnings.net), (5000, 7700));
      expect(
        () => EarningsDto.fromMap({...data}..remove('net')),
        throwsFormatException,
      );
    });
  });

  group('debt', () {
    test('new work stops at the limit, without what is frozen', () {
      bool stops(int balance, {int frozen = 0, int limit = 5000}) => WalletDebt(
        Wallet(balance: balance, frozen: frozen),
        WalletSettings(debtLimit: limit),
      ).stopsWork;
      expect(stops(-4999), isFalse);
      expect(stops(-5000), isTrue);
      expect(stops(-5000, limit: 5001), isFalse);
      expect(stops(3000), isFalse);
      // Of the 6000 owed, 2000 is disputed.
      expect(stops(-6000, frozen: -2000), isFalse);
      // A frozen credit does not pay the debt.
      expect(stops(-3000, frozen: 2000), isTrue);
      expect(WalletDebt(const Wallet(balance: -900000), null).stopsWork, false);
    });

    test('the settings are read, and have a limit without a document', () {
      expect(WalletSettingsDto.fromMap(null).debtLimit, 5000);
      expect(WalletSettingsDto.fromMap(null).payTo, isNull);
      final saved = WalletSettingsDto.fromMap({
        'debtLimit': 20000,
        'payTo': ' محفظة الشركة ',
      });
      expect((saved.debtLimit, saved.payTo), (20000, 'محفظة الشركة'));
      expect(WalletSettingsDto.fromMap({'payTo': ' '}).payTo, isNull);
    });

    for (final (balance, card, line) in [
      (-5000, findsOneWidget, findsNothing),
      (-4999, findsNothing, findsOneWidget),
      (0, findsNothing, findsNothing),
      (700, findsNothing, findsNothing),
    ]) {
      testWidgets('a balance of $balance on the orders and the wallet', (
        tester,
      ) async {
        app.wallet.wallet = Success(Wallet(balance: balance));
        await openHome(tester);
        for (final tab in ['المتاح', 'المحفظة']) {
          if (tab == 'المحفظة') await tapText(tester, tab);
          expect(find.text('سدّد المديونية'), card, reason: tab);
          expect(find.textContaining('هتقف لحد ما تسدّد'), line, reason: tab);
        }
      });
    }

    testWidgets('paying from the orders writes the amount in the form', (
      tester,
    ) async {
      app.wallet
        ..wallet = const Success(Wallet(balance: -7550))
        ..settings = const Success(WalletSettings(payTo: 'محفظة الشركة'));
      await openHome(tester);
      expect(find.textContaining(formatPrice(7550)), findsOneWidget);
      await tapText(tester, 'سدّد المديونية');
      expect(find.byType(DepositScreen), findsOneWidget);
      expect(find.widgetWithText(TextField, '75.50'), findsOneWidget);
      expect(find.text('محفظة الشركة'), findsOneWidget);
    });

    testWidgets('the wallet works when the rules refuse the new documents', (
      tester,
    ) async {
      final repo = WalletRepoImpl(_RefusedSource());
      app.wallet
        ..wallet = const Success(Wallet(balance: -90000))
        ..settings = (await tester.runAsync(() => repo.watchSettings().first))!
        ..requests = (await tester.runAsync(() => repo.watchRequests().first))!;
      await openHome(tester);
      await tapText(tester, 'المحفظة');
      expect(find.text('عليك للشركة'), findsOneWidget);
      expect(find.text('سدّد المديونية'), findsNothing);
      expect(
        find.textContaining('علشان الطلبات الجديدة ما تقفش'),
        findsOneWidget,
      );

      await tapText(tester, 'شحن المحفظة');
      expect(find.text('ادفع على'), findsNothing);
      expect(find.text('ابعت الطلب'), findsOneWidget);
      // Not that they should sign in again.
      expect(find.text('مقدرناش نحمّل طلبات الشحن دلوقتي'), findsOneWidget);
    });

    test('the refusal of the server says how much', () {
      String messageOf(Map<String, Object> details) =>
          toCallableError<void>(_refusal(details)).messageError;
      expect(
        messageOf({'reason': 'wallet-debt', 'owed': 6000}),
        contains(formatPrice(6000)),
      );
      expect(messageOf({'reason': 'wallet-debt'}), contains('سدّدها'));
    });
  });

  group('deposit', () {
    Future<void> fill(WidgetTester tester, String amount, String note) async {
      await tester.enterText(find.byType(TextField).first, amount);
      await tester.enterText(find.byType(TextField).last, note);
      await tester.pump();
    }

    Future<void> addPhoto(WidgetTester tester) async {
      await tapText(tester, 'صورة إثبات الدفع');
      await tapText(tester, 'اختار من الصور');
    }

    testWidgets('the form needs an amount, a note and a photo', (tester) async {
      await openHome(tester);
      await push(tester, AppRoutes.deposit);
      await tapText(tester, 'ابعت الطلب');
      expect(find.text('اكتب مبلغ صحيح أكبر من صفر'), findsOneWidget);
      expect(find.text('اكتب دفعت إزاي'), findsOneWidget);

      await fill(tester, '1000000.01', '  ');
      await tapText(tester, 'ابعت الطلب');
      expect(find.text('المبلغ ده أكبر من المسموح'), findsOneWidget);
      expect(find.text('اكتب دفعت إزاي'), findsOneWidget);

      await fill(tester, '50.5', 'تحويل');
      await tapText(tester, 'ابعت الطلب');
      expect(find.text('ضيف صورة إثبات الدفع الأول'), findsOneWidget);
      expect(app.wallet.deposits, isEmpty);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await addPhoto(tester);
      expect(app.wallet.photosFromGallery, [true]);
      await tapText(tester, 'ابعت الطلب');
      final sent = app.wallet.deposits.single;
      expect(
        (sent.amount, sent.note, sent.photo),
        (5050, 'تحويل', 'walletRequests/u/1.jpg'),
      );
      expect(find.text('طلبك وصل، والمسؤول هيراجعه'), findsOneWidget);
      // Ready for another payment.
      expect(find.text('50.5'), findsNothing);
      expect(find.text('صورة إثبات الدفع'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('a retry keeps the id and does not upload again', (
      tester,
    ) async {
      app.wallet.uploadError = 'الرفع فشل';
      await openHome(tester);
      await push(tester, AppRoutes.deposit, 5000);
      await fill(tester, '50', 'تحويل');
      await addPhoto(tester);
      await tapText(tester, 'ابعت الطلب');
      expect(find.text('الرفع فشل'), findsOneWidget);
      expect(app.wallet.deposits, isEmpty);

      app.wallet
        ..uploadError = null
        ..depositAnswer = const AppError('النت فصل');
      await tapText(tester, 'جرّب تاني');
      expect(find.text('النت فصل'), findsOneWidget);
      app.wallet.depositAnswer = const Success(DepositAnswer.saved);
      await tapText(tester, 'جرّب تاني');

      final [first, second] = app.wallet.deposits;
      expect(second.id, first.id);
      expect(second.photo, first.photo);
      expect(app.wallet.uploads, hasLength(2));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    test('the id changes only after an answer that ends the request', () async {
      final cubit = serviceLocator<DepositCubit>();
      Future<void> send() async {
        await cubit.take(fromGallery: false);
        await cubit.send(amount: 100, note: 'n');
      }

      app.wallet.depositAnswer = const AppError('x');
      await send();
      // Another photo is still the same request.
      app.wallet.depositAnswer = const Success(DepositAnswer.photoRefused);
      await send();
      expect(
        (cubit.state! as ErrorState).error,
        contains('مستخدمة في طلب شحن تاني'),
      );
      app.wallet.depositAnswer = const Success(DepositAnswer.savedBefore);
      await send();
      expect((cubit.state! as ErrorState).error, contains('راجع طلبات الشحن'));
      app.wallet.depositAnswer = const Success(DepositAnswer.saved);
      await send();
      cubit.startAgain();
      await send();
      final ids = [for (final form in app.wallet.deposits) form.id];
      expect(ids.sublist(0, 3).toSet(), hasLength(1));
      expect(ids.toSet(), hasLength(3));
      expect(app.wallet.photosFromGallery, everyElement(isFalse));
      await cubit.close();
    });

    testWidgets('a used photo is said plainly and has to be replaced', (
      tester,
    ) async {
      app.wallet
        ..lostPhoto = 'lost.jpg'
        ..depositAnswer = const Success(DepositAnswer.photoRefused);
      await openHome(tester);
      await push(tester, AppRoutes.deposit);
      // The photo that was taken while Android had closed the app is back.
      expect(find.text('استبدال الصورة'), findsOneWidget);
      await fill(tester, '50', 'تحويل');
      await tapText(tester, 'ابعت الطلب');
      expect(find.textContaining('مستخدمة في طلب شحن تاني'), findsOneWidget);
      expect(find.text('استبدال الصورة'), findsNothing);
      expect(find.text('صورة إثبات الدفع'), findsOneWidget);
    });

    testWidgets('the requests show their status and why one was rejected', (
      tester,
    ) async {
      app.wallet.requests = Success([
        _request('a', WalletRequestStatus.pending),
        _request('b', WalletRequestStatus.approved, reviewNote: 'وصلت'),
        _request('c', WalletRequestStatus.rejected, reviewNote: 'مش واضحة'),
      ]);
      await openHome(tester);
      await push(tester, AppRoutes.deposit);
      expect(find.byType(WalletRequestCard), findsNWidgets(3));
      for (final text in [
        'بيتراجع',
        'اتوافق عليه',
        'اترفض',
        'سبب الرفض: مش واضحة',
        'تحويل a',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    test('the refusals of the server are told apart', () {
      DepositAnswer? of(Map<String, Object> details) =>
          WalletRequestDto.refusalOf(_refusal(details));
      expect(
        of({'reason': 'invalid-input', 'field': 'photo'}),
        DepositAnswer.photoRefused,
      );
      expect(of({'reason': 'photo-missing'}), DepositAnswer.photoRefused);
      expect(
        of({'reason': 'invalid-input', 'field': 'requestId'}),
        DepositAnswer.savedBefore,
      );
      expect(of({'reason': 'invalid-input', 'field': 'amount'}), isNull);
      expect(of({'reason': 'not-allowed'}), isNull);
      expect(WalletRequestDto.refusalOf(Exception()), isNull);
    });

    test('requests are read and unreadable ones skipped', () {
      final at = Timestamp.fromDate(DateTime(2026, 12, 28));
      final data = <String, dynamic>{
        'walletId': 'u',
        'amount': 5000,
        'note': 'تحويل',
        'status': 'rejected',
        'reviewNote': 'مش واضحة',
        'createdAt': at,
      };
      final request = WalletRequestDto.fromMap('r', data)!;
      expect(request.status, WalletRequestStatus.rejected);
      expect(
        (request.amount, request.reviewNote, request.createdAt),
        (5000, 'مش واضحة', at.toDate()),
      );
      for (final bad in [
        {...data, 'status': 'new'},
        {...data, 'amount': '5000'},
        {...data}..remove('createdAt'),
      ]) {
        expect(WalletRequestDto.fromMap('bad', bad), isNull, reason: '$bad');
      }
    });
  });

  group('bonus and deposit entries', () {
    test('they are read, and a frozen copy keeps the other reason', () {
      for (final type in [LedgerType.bonus, LedgerType.deposit]) {
        final data = <String, dynamic>{
          'walletId': 'u',
          'type': type.name,
          'amount': 5000,
          'earned': 0,
          'commission': 0,
          'cash': 0,
          'reason': 'شغل ممتاز',
          'createdAt': Timestamp.fromDate(DateTime(2026, 12, 28)),
        };
        final entry = LedgerEntryDto.fromMap('e', data)!;
        expect(
          (entry.type, entry.amount, entry.reason),
          (type, 5000, 'شغل ممتاز'),
        );
        final frozen = LedgerEntryDto.frozenFromMap('e', data)!;
        expect((frozen.reason, frozen.frozenReason), (null, 'شغل ممتاز'));
      }
    });

    testWidgets('the wallet names them', (tester) async {
      app.wallet.entries = [bonusEntry('b'), depositEntry('d')];
      await openHome(tester);
      await tapText(tester, 'المحفظة');
      expect(find.text('مكافأة'), findsOneWidget);
      expect(find.text('السبب: شغل ممتاز'), findsOneWidget);
      expect(find.text('الملاحظة: تحويل'), findsOneWidget);
      expect(
        find.text('لصالحك: اتضاف لرصيدك ${formatPrice(5000)}'),
        findsNWidgets(2),
      );
    });
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('the money screens fit 320 px, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      app.wallet
        ..wallet = const Success(Wallet(balance: -123456750))
        ..settings = Success(WalletSettings(payTo: 'INSTAPAY-${'12345' * 9}'))
        ..earnings = const Success(
          Earnings(
            orders: 12345,
            errands: 12345,
            deliveryFees: 123456700,
            errandsTotal: 123456700,
            commission: 123456700,
            bonuses: 123456700,
            net: 246913400,
          ),
        )
        ..entries = [orderEntry('b', number: 123456), bonusEntry('c')]
        ..requests = Success([
          _request('a', WalletRequestStatus.pending),
          _request(
            'c',
            WalletRequestStatus.rejected,
            reviewNote: 'الصورة مش واضحة ' * 9,
          ),
        ]);
      Future<void> check(String screen) async {
        // Not on the way: a button that is half scrolled away counts as small.
        Future<void> checkTaps() => expectLater(
          tester,
          meetsGuideline(iOSTapTargetGuideline),
          reason: screen,
        );
        await checkTaps();
        for (var i = 0; i < 20; i++) {
          await tester.dragFrom(const Offset(300, 400), const Offset(0, -300));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: screen);
        }
        await checkTaps();
      }

      await app.open(
        tester,
        access: AccountAccess.driver,
        theme: theme,
        language: language,
      );
      expect(find.text(texts.payDebt), findsOneWidget);
      await check('stopped');
      app.wallet.wallet = const Success(Wallet(balance: -4900));
      await tester.pumpWidget(const SizedBox());
      await app.open(
        tester,
        access: AccountAccess.driver,
        theme: theme,
        language: language,
      );
      await check('owing');
      await push(tester, AppRoutes.earnings);
      await check('earnings');
      app.wallet.lostPhoto = 'lost.jpg';
      await push(tester, AppRoutes.deposit, 123456750);
      await check('deposit');
      expect(
        tester
            .getSize(find.widgetWithText(CustomButton, texts.depositSend))
            .height,
        greaterThanOrEqualTo(44),
      );
    });
  }
}
