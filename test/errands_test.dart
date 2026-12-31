import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/errands/data/model/errand_dto.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_labels.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/proof_cubit.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_errands.dart';
import 'fakes.dart';

void main() {
  late DriverHarness app;
  late FakeErrandsRepo repo;

  setUp(() {
    app = DriverHarness();
    repo = app.errands;
  });
  tearDown(serviceLocator.reset);

  Future<void> openTab(WidgetTester tester) async {
    await app.open(tester, access: AccountAccess.driver);
    await tapText(tester, 'الإيرند');
  }

  Future<void> openRoute(
    WidgetTester tester,
    String route, [
    Object? arguments,
  ]) async {
    await app.open(tester, access: AccountAccess.driver);
    app.navigation.navigatorKey.currentState!.pushNamed(
      route,
      arguments: arguments,
    );
    await tester.pumpAndSettle();
  }

  Future<void> openErrand(WidgetTester tester, [String id = 'a']) =>
      openRoute(tester, AppRoutes.errand, id);

  group('list', () {
    testWidgets('shows open errands without address or phone', (tester) async {
      repo.errands = {'a': errand('a')};
      await openTab(tester);

      expect(find.text('طلب a'), findsOneWidget);
      expect(find.textContaining('120'), findsOneWidget);
      expect(find.textContaining('شارع'), findsNothing);
      expect(find.textContaining('01001234567'), findsNothing);
      expect(repo.contactReads, 0);
    });

    testWidgets('has skeleton, empty and error states', (tester) async {
      repo.isSilent = true;
      await app.open(tester, access: AccountAccess.driver);
      await tester.tap(find.text('الإيرند'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(Skeleton), findsOneWidget);

      repo
        ..isSilent = false
        ..listError = 'مفيش نت';
      app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.myOffers);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('مفيش نت'), findsOneWidget);

      repo.listError = null;
      await tester.tap(find.text('جرّب تاني'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('لسه ما بعتش عروض'), findsOneWidget);
    });

    testWidgets('is empty, then live', (tester) async {
      await openTab(tester);
      expect(find.text('مفيش طلبات خدمة دلوقتي'), findsOneWidget);

      repo.change(() => repo.errands['a'] = errand('a'));
      await tester.pumpAndSettle();
      expect(find.text('طلب a'), findsOneWidget);
    });

    testWidgets('pages, and loses nothing when new ones arrive', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      repo.pageSize = 2;
      repo.errands = {
        for (var i = 1; i <= 3; i++) '$i': errand('$i', minutesAgo: i),
      };
      await openTab(tester);
      expect(find.text('طلب 3'), findsNothing);

      await tapText(tester, 'اعرض كمان');
      expect(find.text('طلب 3'), findsOneWidget);
      expect(find.text('اعرض كمان'), findsNothing);

      repo.change(() => repo.errands['0'] = errand('0'));
      await tester.pumpAndSettle();
      for (var i = 0; i <= 2; i++) {
        expect(find.text('طلب $i'), findsOneWidget);
      }
      await tapText(tester, 'اعرض كمان');
      expect(find.text('طلب 3'), findsOneWidget);
    });
  });

  group('offer', () {
    OfferForm sent() => repo.actions.single as OfferForm;

    testWidgets('at the posted price', (tester) async {
      repo.errands = {'a': errand('a', revision: 3)};
      await openErrand(tester);

      await tester.tap(find.textContaining('اقبل بـ'));
      await tester.pumpAndSettle();
      await tapText(tester, 'ابعت العرض');

      expect(sent().price, 12000);
      expect(sent().revision, 3);
      expect(sent().note, isNull);
      expect(find.text('عرضك وصل للعميل'), findsOneWidget);
      AppToast.hide();
    });

    testWidgets('below the posted price with a note, as the server allows', (
      tester,
    ) async {
      repo.errands = {'a': errand('a')};
      await openErrand(tester);

      await tapText(tester, 'ابعت عرض تاني');
      await tapText(tester, 'ابعت العرض');
      expect(find.text('اكتب سعر أكبر من صفر'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '99.5');
      await tester.enterText(find.byType(TextField).last, ' قريب مني ');
      // The customer edits while the sheet is open.
      repo.change(() => repo.errands['a'] = errand('a', revision: 2));
      await tapText(tester, 'ابعت العرض');

      expect(sent().price, 9950);
      expect(sent().note, 'قريب مني');
      expect(sent().revision, 1, reason: 'the revision that was read');
      AppToast.hide();
    });

    testWidgets('can be changed and withdrawn', (tester) async {
      repo
        ..errands = {'a': errand('a')}
        ..offers = {'a': offer('a', price: 15000, note: 'بعيد')};
      await openErrand(tester);
      expect(find.textContaining('اقبل بـ'), findsNothing);
      expect(find.text('مستني رد العميل'), findsOneWidget);

      await tapText(tester, 'غيّر عرضك');
      expect(find.widgetWithText(TextField, '150'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '140');
      await tapText(tester, 'ابعت العرض');
      expect(sent().price, 14000);
      expect(sent().note, 'بعيد');
      AppToast.hide();

      await tapText(tester, 'اسحب عرضك');
      await tapText(tester, 'أيوه، اسحبه');
      expect(repo.actions.last, ('withdraw', 'a'));
      AppToast.hide();
    });

    testWidgets('shows why the server refused', (tester) async {
      repo
        ..errands = {'a': errand('a')}
        ..actionError = 'العميل عدّل الطلب';
      await openErrand(tester);

      await tester.tap(find.textContaining('اقبل بـ'));
      await tester.pumpAndSettle();
      await tapText(tester, 'ابعت العرض');

      expect(find.text('العميل عدّل الطلب'), findsOneWidget);
      AppToast.hide();
    });
  });

  group('my offers', () {
    testWidgets('show every state, with a countdown on server time', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      repo
        ..errands = {
          'w': errand('w'),
          'p': errand(
            'p',
            status: ErrandStatus.awaitingPayment,
            paymentDueAt: serverNow.add(const Duration(minutes: 9)),
          ),
          'c': errand('c', status: ErrandStatus.paid),
          'x': errand(
            'x',
            status: ErrandStatus.expired,
            closeReason: ErrandCloseReason.unpaid,
          ),
        }
        ..offers = {
          'w': offer('w', minutesAgo: 1),
          'p': offer('p', status: OfferStatus.accepted, minutesAgo: 2),
          'c': offer('c', status: OfferStatus.accepted, minutesAgo: 3),
          'r': offer('r', status: OfferStatus.rejected, minutesAgo: 4),
          'x': offer('x', status: OfferStatus.expired, minutesAgo: 5),
        };
      await openRoute(tester, AppRoutes.myOffers);

      expect(find.text('مستني رد العميل'), findsOneWidget);
      expect(find.text('مستني الدفع'), findsOneWidget);
      expect(find.textContaining('09:00'), findsOneWidget);
      expect(find.text('اتأكد، تقدر تبدأ'), findsOneWidget);
      expect(find.text('العميل اختار عرض تاني'), findsOneWidget);
      expect(find.text('طلب مبقاش متاح'), findsOneWidget);
      expect(find.text('العميل ما دفعش في الوقت'), findsOneWidget);
    });
  });

  group('details', () {
    testWidgets('waiting for payment has no contact and no start', (
      tester,
    ) async {
      repo
        ..errands = {
          'a': errand(
            'a',
            status: ErrandStatus.awaitingPayment,
            amount: 14000,
            paymentDueAt: serverNow.add(const Duration(minutes: 5)),
          ),
        }
        ..offers = {'a': offer('a', status: OfferStatus.accepted)};
      await openErrand(tester);

      expect(find.textContaining('متبدأش دلوقتي'), findsOneWidget);
      expect(find.textContaining('05:00'), findsOneWidget);
      expect(find.text('ابدأ الخدمة'), findsNothing);
      expect(find.textContaining('شارع'), findsNothing);
      expect(repo.contactReads, 0);
    });

    testWidgets('a cash errand starts at once and says what to collect', (
      tester,
    ) async {
      repo.errands = {
        'a': errand(
          'a',
          status: ErrandStatus.accepted,
          amount: 14000,
          isCash: true,
        ),
      };
      await openErrand(tester);
      expect(find.textContaining('01001234567'), findsOneWidget);
      expect(find.textContaining('كاش'), findsOneWidget);
      await tapText(tester, 'ابدأ الخدمة');
      expect(repo.actions.single, ('start', 'a'));
      AppToast.hide();
      for (final status in [
        ErrandStatus.inProgress,
        ErrandStatus.finished,
        ErrandStatus.completed,
      ]) {
        repo.change(
          () => repo.errands['a'] = errand(
            'a',
            status: status,
            amount: 14000,
            isCash: true,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('كاش'), findsOneWidget, reason: status.name);
        expect(find.textContaining('محجوزة'), findsNothing);
      }
    });

    test('the time the customer chose is read and written', () {
      final at = DateTime(2030, 1, 2, 17, 30);
      final saved = ErrandDto.fromMap('e1', {
        'title': 'x',
        'description': 'x',
        'area': 'x',
        'price': 1,
        'status': 'open',
        'revision': 1,
        'serviceAt': Timestamp.fromDate(at),
      })!;
      expect(saved.serviceAt, at);
      expect(serviceTime(saved), contains('5:30'));
      expect(formatDay(at, now: at.subtract(const Duration(days: 1))), 'بكرة');
    });

    testWidgets('after payment shows the contact and starts', (tester) async {
      repo.errands = {
        'a': errand('a', status: ErrandStatus.paid, amount: 14000),
      };
      await openErrand(tester);

      expect(find.textContaining('01001234567'), findsOneWidget);
      expect(find.text('شارع الجيش، بنها'), findsOneWidget);
      await tapText(tester, 'ابدأ الخدمة');
      expect(repo.actions.single, ('start', 'a'));
      AppToast.hide();

      repo.change(
        () => repo.errands['a'] = errand(
          'a',
          status: ErrandStatus.completed,
          amount: 14000,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('01001234567'), findsNothing);
      expect(find.text('الخدمة خلصت'), findsOneWidget);
      expect(find.textContaining('لسه مش متاحين'), findsOneWidget);
    });

    testWidgets('opens in every status', (tester) async {
      repo.errands = {'a': errand('a')};
      await openErrand(tester);
      for (final status in ErrandStatus.values) {
        repo.change(() => repo.errands['a'] = errand('a', status: status));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: status.name);
        expect(find.text('طلب a'), findsOneWidget, reason: status.name);
      }

      // Another driver was chosen, so the rules hide it.
      repo.change(() {
        repo.errands.clear();
        repo.offers['a'] = offer('a', status: OfferStatus.rejected);
      });
      await tester.pumpAndSettle();
      expect(find.text('الطلب ده مبقاش متاح'), findsOneWidget);
      expect(find.text('العميل اختار عرض تاني'), findsOneWidget);
      expect(find.textContaining('اقبل بـ'), findsNothing);
    });
  });

  group('proof', () {
    ProofDraft draftOf(ProofCubit cubit) =>
        (cubit.state! as SuccessState<ProofDraft>).data;

    test('cannot finish without a photo', () async {
      final cubit = proofCubitOf(repo);
      await cubit.send('a');
      repo.photo = const Success(null);
      await cubit.takePhoto();
      await cubit.send('a');

      expect(cubit.state, isNull);
      expect(repo.uploads, isEmpty);
      expect(repo.actions, isEmpty);
    });

    test('retries the upload with the same photo', () async {
      final cubit = proofCubitOf(repo);
      await cubit.takePhoto();
      repo.uploadError = 'مفيش نت';
      await cubit.send('a');
      expect(draftOf(cubit).error, 'مفيش نت');
      expect(repo.actions, isEmpty);

      await cubit.send('a', note: 'تم');
      expect(repo.uploads, ['photo-1.jpg', 'photo-1.jpg']);
      expect(repo.actions.single, (
        'finish',
        'a',
        'errands/a/proof/2.jpg',
        'تم',
      ));
      expect(draftOf(cubit).isDone, isTrue);
    });

    test('does not upload again when only the finish failed', () async {
      final cubit = proofCubitOf(repo);
      await cubit.takePhoto();
      repo.finishAnswers.add(const AppError('مفيش نت'));
      await cubit.send('a');
      await cubit.send('a');

      expect(repo.uploads, hasLength(1));
      expect(draftOf(cubit).isDone, isTrue);
    });

    test('uploads again when the server did not find the photo', () async {
      final cubit = proofCubitOf(repo);
      await cubit.takePhoto();
      repo.finishAnswers.add(const Success(false));
      await cubit.send('a');
      expect(draftOf(cubit).error, isNotNull);
      await cubit.send('a');

      expect(repo.uploads, hasLength(2));
    });

    test('takes nothing else while sending', () async {
      final cubit = proofCubitOf(repo);
      await cubit.takePhoto();
      repo.uploadGate = Completer();
      final sending = cubit.send('a');
      expect(draftOf(cubit).progress, 0.5);
      repo.photo = const Success('photo-2.jpg');
      await cubit.takePhoto();
      await cubit.send('a');
      expect(draftOf(cubit).photo, 'photo-1.jpg');
      repo.uploadGate!.complete();
      await sending;
      expect(repo.uploads, hasLength(1));
    });

    testWidgets('screen needs a photo, replaces it and closes when done', (
      tester,
    ) async {
      repo.errands = {
        'a': errand('a', status: ErrandStatus.inProgress, amount: 14000),
      };
      await openErrand(tester);
      await tapText(tester, 'خلصت الخدمة');

      await tapText(tester, 'ارفع الإثبات وأنهي الخدمة');
      expect(repo.uploads, isEmpty);

      await tapText(tester, 'صوّر إثبات التنفيذ');
      repo.photo = const Success('photo-2.jpg');
      await tapText(tester, 'استبدل الصورة');
      repo.uploadError = 'مفيش نت';
      await tapText(tester, 'ارفع الإثبات وأنهي الخدمة');
      expect(find.text('مفيش نت'), findsOneWidget);

      await tapText(tester, 'جرّب تاني');
      expect(repo.uploads, ['photo-2.jpg', 'photo-2.jpg']);
      expect(find.text('خلصت الخدمة'), findsOneWidget);
      AppToast.hide();
    });
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('errand screens fit a small phone, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const long = 'توصيل شحنة كبيرة جداً من مكتب البريد الرئيسي في بنها';
      repo
        ..errands = {
          'a': errand('a', title: long, price: 99999999),
          'b': errand('b', title: long, status: ErrandStatus.paid),
          'c': errand(
            'c',
            title: long,
            status: ErrandStatus.awaitingPayment,
            paymentDueAt: serverNow.add(const Duration(minutes: 5)),
          ),
          'd': errand('d', title: long, status: ErrandStatus.inProgress),
        }
        ..offers = {
          'a': offer('a', price: 99999999, note: long),
          'c': offer('c', status: OfferStatus.accepted),
          'e': offer('e', status: OfferStatus.rejected),
        };

      Future<void> check(String screen) async {
        expect(tester.takeException(), isNull, reason: screen);
        await expectLater(
          tester,
          meetsGuideline(iOSTapTargetGuideline),
          reason: screen,
        );
      }

      await app.open(
        tester,
        access: AccountAccess.driver,
        theme: theme,
        language: language,
      );
      await tapText(tester, texts.tabErrands);
      await check('list');
      Future<void> visit(String route, [Object? arguments]) async {
        final navigator = app.navigation.navigatorKey.currentState!;
        navigator.pushNamed(route, arguments: arguments);
        await tester.pumpAndSettle();
        await check('$route $arguments');
      }

      await visit(AppRoutes.myOffers);
      for (final id in ['a', 'b', 'c', 'd', 'e']) {
        await visit(AppRoutes.errand, id);
      }
      await visit(AppRoutes.errand, 'a');
      await tapText(tester, texts.changeOffer);
      await check('offer sheet');
      app.navigation.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      await visit(AppRoutes.errandProof, 'd');
      await tapText(tester, texts.errandProofTake);
      await check('proof with a photo');
    });
  }
}
