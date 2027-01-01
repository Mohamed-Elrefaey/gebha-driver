import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/app_section/view/app_section_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/widget/sign_out_button.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_dto.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_errors.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_settings_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/vehicle_form_screen.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_fleet.dart';
import 'fakes.dart';

void main() {
  group('the data', () {
    final saved = <String, dynamic>{
      'companyId': 'gebha',
      'driverName': 'محمد أحمد',
      'vehicle': <String, dynamic>{
        'type': 'motorcycle',
        'model': 'هوندا 150',
        'plateNumber': 'أ ب ج 1234',
      },
      'status': 'active',
      'sessionId': 'n1',
      'lastOdometerKm': 44700,
      'startKm': 44710,
      'startedAt': Timestamp.fromDate(DateTime(2027, 1, 1, 9)),
    };

    Shift read(Map<String, dynamic>? map, {bool isFromPhone = false}) =>
        ShiftDto.fromMap('s1', map, sessionId: 'n1', isFromPhone: isFromPhone);

    test('a shift is read as the server writes it', () {
      final shift = read(saved);
      expect(shift.status, ShiftStatus.active);
      expect(shift.driverName, 'محمد أحمد');
      expect(shift.vehicle.type, DriverVehicle.motorcycle);
      expect(shift.vehicle.plateNumber, 'أ ب ج 1234');
      expect(shift.startKm, 44710);
      expect(shift.startedAt, DateTime(2027, 1, 1, 9));
      expect(shift.isMySession, isTrue);

      for (final status in ShiftStatus.values) {
        expect(read({...saved, 'status': status.name}).status, status);
      }
      expect(() => read({...saved, 'status': 'new'}), throwsFormatException);
      expect(() => read(null), throwsFormatException);
    });

    test('only the server says that another phone took the shift over', () {
      for (final session in ['n2', null]) {
        final map = {...saved, 'sessionId': session};
        expect(read(map).isMySession, isFalse);
        expect(read(map, isFromPhone: true).isMySession, isTrue);
      }
    });

    test('a license ends on a day or at a time', () {
      for (final value in [
        '2028-05-01',
        Timestamp.fromDate(DateTime(2028, 5)),
      ]) {
        final driver = FleetDriverDto.fromMap({
          'phone': '00201001234567',
          'licenseExpiry': value,
        });
        expect(driver.licenseExpiry, DateTime(2028, 5));
      }
      expect(FleetDriverDto.fromMap(null).phone, isEmpty);
    });

    test('the reasons of the server are worded for the shift', () {
      AppError<void> error(Map<String, Object?> details) => toFleetError(
        FirebaseFunctionsException(
          message: '',
          code: 'failed-precondition',
          details: details,
        ),
      );
      for (final (details, message) in [
        ({'reason': 'open-order'}, 'خلّصه الأول'),
        ({'reason': 'wrong-status'}, 'الوردية'),
        ({'reason': 'photo-missing', 'kind': 'front'}, 'صورة'),
        ({'reason': 'photos-unavailable'}, 'الصور'),
        ({'reason': 'odometer-low', 'lastKm': 44700}, '44,700'),
        ({'reason': 'odometer-jump', 'lastKm': 44700}, '44,700'),
        ({'reason': 'invalid-input'}, 'بيانات'),
      ]) {
        expect(error(details).messageError, contains(message));
      }
      final ended = error({'reason': 'session-ended'});
      expect(ended.type, AppErrorType.unauthorized);
      expect(ended.messageError, contains('الإدارة'));
    });
  });

  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  Future<void> open(WidgetTester tester) =>
      app.open(tester, access: AccountAccess.fleetDriver);

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.byType(ShiftSettingsScreen), findsOneWidget);
  }

  testWidgets('shows the shift in place of the tabs', (tester) async {
    await open(tester);
    expect(find.byType(ShiftScreen), findsOneWidget);
    expect(find.byType(AppSectionScreen), findsNothing);
    for (final text in [
      'ورديتك شغالة',
      'محمد أحمد',
      'هوندا 150',
      'أ ب ج 1234',
      'موتوسيكل بنزين',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.textContaining('0100 123 4567'), findsOneWidget);
    expect(find.textContaining('44,710'), findsOneWidget);
  });

  testWidgets('follows the shift, and offers the photos it needs', (
    tester,
  ) async {
    await open(tester);
    for (final (status, title, photos) in [
      (
        ShiftStatus.awaitingPickup,
        'مستنيين تستلم المركبة',
        'صوّر المركبة واستلمها',
      ),
      (ShiftStatus.active, 'ورديتك شغالة', null),
      (ShiftStatus.returning, 'بتسلّم المركبة', 'صوّر المركبة وسلّمها'),
      (ShiftStatus.settling, 'ورديتك بتتراجع', null),
    ]) {
      app.shifts.move(status);
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      final button = find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(CustomButton),
      );
      expect(button, photos == null ? findsNothing : findsOneWidget);
      if (photos != null) expect(find.text(photos), findsOneWidget);
      expect(find.text('دلوقتي'), findsOneWidget);
    }
  });

  for (final (name, end, message) in <(String, void Function(), String)>[
    (
      'a closed shift',
      () => app.shifts.move(ShiftStatus.closed),
      'الإدارة قفلت ورديتك',
    ),
    (
      'a cancelled shift',
      () => app.shifts.move(ShiftStatus.cancelled),
      'الوردية دي اتلغت',
    ),
    (
      'a session of another phone',
      () => app.shifts.send(
        Success(FakeShiftRepo.shiftIn(ShiftStatus.active, isMySession: false)),
      ),
      'دخولك على الموبايل ده انتهى',
    ),
    (
      'a refused read',
      () => app.shifts.send(
        const AppError('ممنوع', type: AppErrorType.unauthorized),
      ),
      'دخولك على الموبايل ده انتهى',
    ),
    (
      'session-ended from a function',
      () => app.shifts.ends.add(DateTime.now()),
      'دخولك على الموبايل ده انتهى',
    ),
  ]) {
    testWidgets('$name ends the session at once, from any screen', (
      tester,
    ) async {
      await open(tester);
      await openSettings(tester);
      end();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(ShiftSettingsScreen), findsNothing);
      expect(find.textContaining(message), findsOneWidget);
      expect(app.session.access, AccountAccess.signedOut);
    });
  }

  testWidgets('a slow answer about the session before ends nothing', (
    tester,
  ) async {
    await open(tester);
    app.shifts.ends.add(DateTime.now().subtract(const Duration(minutes: 1)));
    await tester.pumpAndSettle();
    expect(find.byType(ShiftScreen), findsOneWidget);
  });

  testWidgets('being offline keeps the driver in, with the last shift', (
    tester,
  ) async {
    await open(tester);
    app.session.error = 'مفيش إنترنت';
    app.shifts.send(
      const AppError('مفيش إنترنت', type: AppErrorType.noInternet),
    );
    await resumeApp(tester);
    expect(find.text('ورديتك شغالة'), findsOneWidget);
    expect(app.session.access, AccountAccess.fleetDriver);
  });

  testWidgets('loads with a skeleton and offers a retry', (tester) async {
    app.shifts
      ..shift = null
      ..driver = null;
    app.session.access = AccountAccess.fleetDriver;
    await app.start(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Skeleton), findsOneWidget);

    app.shifts.send(
      const AppError('مفيش إنترنت', type: AppErrorType.noInternet),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('مفيش إنترنت'), findsOneWidget);
    app.shifts.shift = Success(FakeShiftRepo.shiftIn(ShiftStatus.active));
    await tester.tap(find.text('جرّب تاني'));
    await tester.pump();
    await tester.pump();
    expect(find.text('ورديتك شغالة'), findsOneWidget);
  });

  testWidgets('the vehicle is handed in from the settings, and taken back', (
    tester,
  ) async {
    await open(tester);
    await openSettings(tester);
    expect(find.byType(SignOutButton), findsNothing);
    expect(find.text('تسجيل الخروج'), findsNothing);

    final button = find.widgetWithText(CustomButton, 'تسليم المركبة');
    app.shifts.answer = const AppError('معاك طلب لسه مفتوح');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('معاك طلب لسه مفتوح'), findsOneWidget);
    expect(button, findsOneWidget);

    app.shifts.answer = const Success(null);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(VehicleFormScreen), findsOneWidget);
    // The photos of an earlier return are old.
    expect(app.shiftWork.discarded, contains(ShiftStage.handIn));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(button, findsNothing);
    expect(find.text('كمّل التسليم'), findsOneWidget);
    await tapText(tester, 'ارجع للوردية');
    expect(button, findsOneWidget);
    expect(app.shifts.actions, ['startReturn', 'startReturn', 'cancelReturn']);
  });

  testWidgets('the vehicle is not handed in before it is taken', (
    tester,
  ) async {
    await open(tester);
    await openSettings(tester);
    for (final status in [ShiftStatus.awaitingPickup, ShiftStatus.settling]) {
      app.shifts.move(status);
      await tester.pumpAndSettle();
      final button = tester.widget<CustomButton>(
        find.widgetWithText(CustomButton, 'تسليم المركبة'),
      );
      expect(button.onTap, isNull, reason: status.name);
    }
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('fits at 320 px, ${theme.name} $language', (tester) async {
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

      await app.open(
        tester,
        access: AccountAccess.fleetDriver,
        theme: theme,
        language: language,
      );
      for (final status in [
        ShiftStatus.awaitingPickup,
        ShiftStatus.active,
        ShiftStatus.returning,
        ShiftStatus.settling,
      ]) {
        app.shifts.move(status);
        await tester.pumpAndSettle();
        await check(status.name);
      }
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      for (final status in [ShiftStatus.active, ShiftStatus.returning]) {
        app.shifts.move(status);
        await tester.pumpAndSettle();
        await check('settings ${status.name}');
      }
    });
  }
}
