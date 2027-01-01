import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/vehicle_form_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_fleet.dart';
import 'fakes.dart';

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  /// Opens the form from the shift's screen.
  Future<void> openForm(
    WidgetTester tester, {
    ShiftStatus status = ShiftStatus.awaitingPickup,
    String button = 'صوّر المركبة واستلمها',
  }) async {
    app.shifts.shift = Success(FakeShiftRepo.shiftIn(status));
    await app.open(tester, access: AccountAccess.fleetDriver);
    await tapText(tester, button);
    expect(find.byType(VehicleFormScreen), findsOneWidget);
  }

  ShiftWork refusedWork(
    WorkRefusal refusal, {
    int? lastKm,
    ShiftPhotoKind? missing,
  }) {
    final form = FakeVehicleFormRepo.filled(ShiftStage.pickup);
    app.vehicleForms.forms[ShiftStage.pickup] = form;
    final work = ShiftWork(
      requestId: 'r0',
      shiftId: 's1',
      stage: ShiftStage.pickup,
      odometerKm: 44710,
      fuel: FuelLevel.half,
      takenAt: DateTime(2027),
      photos: form.photos,
    ).refused(refusal, lastKm: lastKm, missing: missing);
    app.shiftWork
      ..waiting = work
      ..answers.add(Success(work));
    return work;
  }

  Future<void> type(WidgetTester tester, String reading) async {
    await tester.enterText(find.byType(TextField), reading);
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) => tapText(tester, 'التالي');

  testWidgets('the vehicle is taken page by page', (tester) async {
    await openForm(tester);
    expect(find.textContaining('خطوة 1 من 4'), findsOneWidget);
    expect(find.textContaining('44,700'), findsOneWidget);

    await next(tester);
    expect(find.text('محتاجين صورة العداد الأول'), findsOneWidget);
    await tapText(tester, 'صورة العداد');
    await next(tester);
    expect(find.text('اكتب قراءة العداد الأول'), findsOneWidget);
    // Arabic digits are read too.
    await type(tester, '٤٤٧١٠');
    await next(tester);

    expect(find.textContaining('خطوة 2 من 4'), findsOneWidget);
    await tapText(tester, 'صورة مؤشر البنزين');
    await next(tester);
    expect(find.text('اختار مستوى البنزين الأول'), findsOneWidget);
    await tapText(tester, '3 ترباع');
    await next(tester);

    for (final side in [
      'صورة المركبة من قدام',
      'صورة المركبة من ورا',
      'صورة الناحية الشمال',
      'صورة الناحية اليمين',
    ]) {
      await tapText(tester, side);
    }
    await next(tester);

    expect(find.textContaining('44,710'), findsOneWidget);
    expect(app.shiftWork.added, isEmpty);
    app.shiftWork.answers.add(const AppError('مفيش إنترنت'));
    await tapText(tester, 'أكد الاستلام');
    expect(find.byType(ShiftScreen), findsOneWidget);
    expect(find.byType(VehicleFormScreen), findsNothing);
    final work = app.shiftWork.added.single;
    expect(work.stage, ShiftStage.pickup);
    expect(work.odometerKm, 44710);
    expect(work.fuel, FuelLevel.threeQuarters);
    expect(work.photos.map((photo) => photo.kind), ShiftStage.pickup.photos);
    expect(
      work.photos.map((photo) => photo.location),
      everyElement(const GeoPosition(30.46, 31.18)),
    );
    expect(work.confirmedJump, isFalse);
    // It is being sent, so it is not photographed again.
    expect(app.shiftWork.sends, 1);
    expect(find.text('صوّر المركبة واستلمها'), findsNothing);
    await tester.pump(ShiftWorkCubit.retryEvery);
  });

  testWidgets('the vehicle is handed in where it is parked', (tester) async {
    app.vehicleForms.forms[ShiftStage.handIn] = FakeVehicleFormRepo.filled(
      ShiftStage.handIn,
    );
    await openForm(
      tester,
      status: ShiftStatus.returning,
      button: 'صوّر المركبة وسلّمها',
    );
    // All of it is there, so it opens on the review.
    expect(find.textContaining('خطوة 5 من 5'), findsOneWidget);
    await tapText(tester, 'مكان المركبة');
    expect(find.textContaining('خطوة 1 من 5'), findsOneWidget);
    await tapText(tester, 'استبدال الصورة');
    expect(app.vehicleForms.taken, [ShiftPhotoKind.place]);
    await next(tester);
    await tapText(tester, 'أكد التسليم');
    final work = app.shiftWork.added.single;
    expect(work.stage, ShiftStage.handIn);
    expect(work.photos, hasLength(7));
    expect(work.photos.last.id, 'place1');
  });

  testWidgets('every change is kept, and the form goes on from there', (
    tester,
  ) async {
    await openForm(tester);
    await tapText(tester, 'صورة العداد');
    await type(tester, '44710');
    await next(tester);
    expect(
      app.vehicleForms.forms[ShiftStage.pickup]?.photos.single.kind,
      ShiftPhotoKind.odometer,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('خطوة 1 من 4'), findsOneWidget);
    expect(find.text('44710'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ShiftScreen), findsOneWidget);
    await tapText(tester, 'صوّر المركبة واستلمها');
    expect(find.textContaining('خطوة 2 من 4'), findsOneWidget);
  });

  testWidgets('a photo from before Android closed the app is there', (
    tester,
  ) async {
    app.vehicleForms.lost = FakeVehicleFormRepo.photoOf(ShiftPhotoKind.left);
    await openForm(tester);
    expect(find.textContaining('خطوة 3 من 4'), findsOneWidget);
    expect(
      app.vehicleForms.forms[ShiftStage.pickup]?.photos.single.kind,
      ShiftPhotoKind.left,
    );
  });

  testWidgets('says why a photo was not taken or not kept', (tester) async {
    await openForm(tester);
    app.vehicleForms.camera = const AppError('اسمح بالكاميرا');
    await tapText(tester, 'صورة العداد');
    expect(find.text('اسمح بالكاميرا'), findsOneWidget);
    app.vehicleForms.camera = const Success(null);
    await tapText(tester, 'صورة العداد');
    app.vehicleForms
      ..camera = null
      ..saveError = 'مفيش مساحة';
    await tapText(tester, 'صورة العداد');
    expect(find.text('مفيش مساحة'), findsOneWidget);
  });

  testWidgets('the location is asked for, and photos work without it', (
    tester,
  ) async {
    app.tracking
      ..phoneAccess = LocationAccess.denied
      ..answer = LocationAccess.denied;
    await openForm(tester);
    expect(find.text('بيّن الصور اتاخدت فين'), findsOneWidget);
    expect(app.tracking.requests, 0);
    await tapText(tester, 'صورة العداد');
    final photo = app.vehicleForms.forms[ShiftStage.pickup]!.photos.single;
    expect(photo.location, isNull);

    app.tracking.answer = LocationAccess.granted;
    await tapText(tester, 'اسمح بالموقع');
    expect(app.tracking.requests, 1);
    expect(find.text('بيّن الصور اتاخدت فين'), findsNothing);
  });

  testWidgets('a low reading is corrected where it was typed', (tester) async {
    refusedWork(WorkRefusal.odometerLow, lastKm: 45000);
    await openForm(tester, button: 'راجعها وابعت تاني');
    expect(find.textContaining('خطوة 1 من 4'), findsOneWidget);
    expect(find.textContaining('45,000'), findsOneWidget);
    await type(tester, '45010');
    // Nothing else is missing, so the review is next.
    await next(tester);
    expect(find.textContaining('خطوة 4 من 4'), findsOneWidget);
    await tapText(tester, 'أكد الاستلام');
    expect(app.shiftWork.added.single.odometerKm, 45010);
    expect(app.shiftWork.added.single.confirmedJump, isFalse);
  });

  testWidgets('a far reading is confirmed, or corrected', (tester) async {
    refusedWork(WorkRefusal.odometerJump, lastKm: 44000);
    await openForm(tester, button: 'راجعها وابعت تاني');
    expect(find.textContaining('44,000'), findsOneWidget);
    await type(tester, '44010');
    expect(find.text('التالي'), findsOneWidget);
    await type(tester, '44710');
    await tapText(tester, 'القراءة صح، ابعت');
    expect(app.shiftWork.added.single.odometerKm, 44710);
    expect(app.shiftWork.added.single.confirmedJump, isTrue);
  });

  testWidgets('a missing photo opens its page', (tester) async {
    refusedWork(WorkRefusal.photoMissing, missing: ShiftPhotoKind.right);
    await openForm(tester, button: 'راجعها وابعت تاني');
    expect(find.textContaining('خطوة 3 من 4'), findsOneWidget);
    expect(find.text('محتاجين صورة الناحية اليمين الأول'), findsOneWidget);
  });

  testWidgets('a refusal is not shown once the shift moved on', (tester) async {
    refusedWork(WorkRefusal.shiftChanged);
    await app.open(tester, access: AccountAccess.fleetDriver);
    expect(find.text('راجعها وابعت تاني'), findsNothing);
  });

  testWidgets('leaves when something else moves the shift', (tester) async {
    await openForm(tester);
    app.shifts.move(ShiftStatus.active);
    await tester.pumpAndSettle();
    expect(find.byType(VehicleFormScreen), findsNothing);
    expect(find.byType(ShiftScreen), findsOneWidget);
  });

  testWidgets('an error of the queue stays on the form', (tester) async {
    app.vehicleForms.forms[ShiftStage.pickup] = FakeVehicleFormRepo.filled(
      ShiftStage.pickup,
    );
    app.shiftWork.addError = 'مفيش مساحة';
    await openForm(tester);
    await tapText(tester, 'أكد الاستلام');
    expect(find.text('مفيش مساحة'), findsOneWidget);
    expect(find.byType(VehicleFormScreen), findsOneWidget);
  });

  testWidgets('shows what was sent, and sends again when asked', (
    tester,
  ) async {
    const proof = UploadProof(path: 'p', version: 1, signature: 's');
    final form = FakeVehicleFormRepo.filled(ShiftStage.handIn);
    app.shifts.shift = Success(FakeShiftRepo.shiftIn(ShiftStatus.returning));
    app.shiftWork
      ..waiting = ShiftWork(
        requestId: 'r0',
        shiftId: 's1',
        stage: ShiftStage.handIn,
        odometerKm: 44710,
        fuel: FuelLevel.half,
        takenAt: DateTime(2027),
        photos: [
          form.photos.first.copyWith(proof: proof),
          ...form.photos.skip(1),
        ],
      )
      ..answers.add(const AppError('معاك طلب لسه مفتوح'));
    await app.open(tester, access: AccountAccess.fleetDriver);
    expect(find.text('اتبعت 1 من 7 صور'), findsOneWidget);
    expect(find.text('معاك طلب لسه مفتوح'), findsOneWidget);
    expect(find.text('صوّر المركبة وسلّمها'), findsNothing);

    // The server may have it already, so it is not taken back.
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tapText(tester, 'ارجع للوردية');
    expect(app.shifts.actions, isEmpty);
    expect(find.textContaining('فيه صور لسه بتتبعت'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await tapText(tester, 'ابعت دلوقتي');
    expect(app.shiftWork.sends, 2);
    expect(find.text('اتبعت 1 من 7 صور'), findsNothing);
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('fits at 320 px, ${theme.name} $language', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      Future<void> check(String screen) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: screen);
        await expectLater(
          tester,
          meetsGuideline(iOSTapTargetGuideline),
          reason: screen,
        );
      }

      app.tracking.phoneAccess = LocationAccess.denied;
      app.shifts.shift = Success(FakeShiftRepo.shiftIn(ShiftStatus.returning));
      await app.open(
        tester,
        access: AccountAccess.fleetDriver,
        theme: theme,
        language: language,
      );
      unawaited(
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .pushNamed('/vehicle-form', arguments: ShiftStage.handIn),
      );
      await check('empty');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      app.vehicleForms.forms[ShiftStage.handIn] = FakeVehicleFormRepo.filled(
        ShiftStage.handIn,
      );
      unawaited(
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .pushNamed('/vehicle-form', arguments: ShiftStage.handIn),
      );
      await check('review');
      for (var page = 4; page > 0; page--) {
        await tester.binding.handlePopRoute();
        await check('page $page');
      }
    });
  }
}
