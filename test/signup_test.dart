import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/access/presentation/view/screens/waiting_approval_screen.dart';
import 'package:gebha_driver/features/app_section/view/app_section_screen.dart';
import 'package:gebha_driver/features/signup/data/model/driver_application_dto.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/presentation/view/screens/signup_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_signup.dart';
import 'fakes.dart';

final offline = FirebaseException(plugin: 'test', code: 'unavailable');
const offlineMessage = 'مفيش اتصال بالإنترنت، اتأكد وجرّب تاني';

/// Taps the first of several widgets with [text].
Future<void> tapFirst(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

void main() {
  late DriverHarness app;
  late SignupHarness signup;

  setUp(() {
    app = DriverHarness();
    signup = SignupHarness();
  });
  tearDown(() async {
    AppToast.hide();
    await serviceLocator.reset();
  });

  /// Opens the signup on top of the waiting screen.
  Future<void> open(WidgetTester tester, {bool settles = true}) async {
    if (app.navigation.navigatorKey.currentState == null) {
      await app.open(tester, access: AccountAccess.notDriver);
    }
    unawaited(
      app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.signup),
    );
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
  }

  void fillDraft(DriverVehicle vehicle, SignupStep step) {
    signup.data
      ..name = 'محمد أحمد'
      ..vehicle = vehicle
      ..plateNumber = vehicle.needsPlate ? 'أ ب ج 1234' : null
      ..step = step
      ..addDocuments([...DriverDocument.personal, ...vehicle.documents]);
  }

  testWidgets('a whole application, from the name to waiting', (tester) async {
    await open(tester);
    expect(find.text('خطوة 1 من 5'), findsOneWidget);
    expect(find.textContaining('0100 123 4567'), findsOneWidget);
    await tapText(tester, 'التالي');
    expect(find.text('اكتب اسمك بالكامل، زي البطاقة'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'محمد 2');
    await tapText(tester, 'التالي');
    expect(find.text('اكتب الاسم حروف بس'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '  محمد   أحمد ');
    await tapText(tester, 'التالي');
    expect(signup.data.name, 'محمد أحمد');

    for (final (label, step) in [
      ('خطوة 2 من 5 · الوش', SignupStep.idFront),
      ('خطوة 2 من 5 · الضهر', SignupStep.idBack),
      ('خطوة 3 من 5', SignupStep.selfie),
    ]) {
      expect(find.text(label), findsOneWidget);
      expect(signup.data.step, step);
      // Nothing goes on without the photo.
      await tapText(tester, 'التالي');
      expect(find.text(label), findsOneWidget);
      expect(find.textContaining('الأول'), findsOneWidget);
      await tapText(tester, 'افتح الكاميرا');
      expect(find.text('اتصورت'), findsOneWidget);
      await tapText(tester, 'التالي');
    }
    expect(signup.camera.taken, [false, false, true]);

    expect(find.text('خطوة 4 من 5'), findsOneWidget);
    await tapText(tester, 'التالي');
    expect(find.text('اختار بتوصّل بإيه الأول'), findsOneWidget);
    await tapText(tester, 'موتوسيكل بنزين');
    await tapText(tester, 'التالي');

    expect(find.text('مستندات الموتوسيكل'), findsOneWidget);
    await tapText(tester, 'كمّل للمراجعة');
    expect(find.text('اكتب رقم اللوحة'), findsOneWidget);
    expect(find.text('محتاجين الرخصة الأول'), findsOneWidget);
    await tapFirst(tester, 'افتح الكاميرا');
    await tapText(tester, 'افتح الكاميرا');
    for (final wrong in ['أ ب ج', '5', 'أ/ب 12']) {
      await tester.enterText(find.byType(TextField), wrong);
      await tapText(tester, 'كمّل للمراجعة');
      expect(find.textContaining('زي ما هو'), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), 'أ ب ج ١٢٣٤');
    await tapText(tester, 'كمّل للمراجعة');
    expect(signup.data.plateNumber, 'أ ب ج 1234');

    expect(find.text('آخر خطوة'), findsOneWidget);
    expect(find.text('كل حاجة جاهزة'), findsOneWidget);
    await tapText(tester, 'ابعت للتفعيل');
    expect(signup.data.submits, 1);
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);
    final waiting = tester.element(find.byType(WaitingApprovalScreen));
    expect(Navigator.of(waiting).canPop(), isFalse);
    for (final (_, path) in signup.uploader.uploads) {
      expect(path, matches(r'^drivers/driver-1/\w+/[0-9a-f]{32}\.jpg$'));
    }
  });

  testWidgets('on foot needs nothing more', (tester) async {
    fillDraft(DriverVehicle.onFoot, SignupStep.vehicleDocs);
    await open(tester);
    expect(find.text('مستندات التوصيل'), findsOneWidget);
    expect(find.text('مفيش مستندات زيادة'), findsOneWidget);
    expect(find.text('تقدر تغيّر نوع المركبة'), findsOneWidget);
    await tapText(tester, 'كمّل للمراجعة');
    expect(find.text('كل حاجة جاهزة'), findsOneWidget);
    expect(find.text('رقم اللوحة'), findsNothing);
  });

  testWidgets('a bicycle needs only its photo', (tester) async {
    fillDraft(DriverVehicle.bicycle, SignupStep.vehicleDocs);
    signup.data.documents.remove(DriverDocument.vehiclePhoto);
    await open(tester);
    expect(find.text('الرخصة'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    await tapText(tester, 'كمّل للمراجعة');
    expect(find.text('محتاجين صورة العجلة الأول'), findsOneWidget);
    await tapText(tester, 'افتح الكاميرا');
    await tapText(tester, 'كمّل للمراجعة');
    expect(find.text('كل حاجة جاهزة'), findsOneWidget);
  });

  testWidgets('another vehicle drops the documents of the one before', (
    tester,
  ) async {
    fillDraft(DriverVehicle.motorcycle, SignupStep.vehicle);
    await open(tester);
    await tapText(tester, 'عربية');
    await tapText(tester, 'التالي');
    expect(find.text('مستندات العربية'), findsOneWidget);
    expect(find.text('افتح الكاميرا'), findsNWidgets(2));
    expect(signup.data.plateNumber, isNull);
    expect(signup.data.documents.keys, DriverDocument.personal);
  });

  testWidgets('comes back to the last step, without the photos', (
    tester,
  ) async {
    fillDraft(DriverVehicle.car, SignupStep.selfie);
    await open(tester);
    expect(find.text('خطوة 3 من 5'), findsOneWidget);
    expect(find.textContaining('اتصورت'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    await tapText(tester, 'صوّر تاني');
    expect(find.byType(Image), findsOneWidget);
    expect(signup.data.documents[DriverDocument.selfie]!.path, isNot('old'));

    // The back button of the phone goes one step back, then out.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('خطوة 2 من 5 · الضهر'), findsOneWidget);
    expect(signup.data.step, SignupStep.idBack);
    await tapText(tester, 'رجوع');
    await tapText(tester, 'رجوع');
    expect(find.text('خطوة 1 من 5'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);
  });

  testWidgets('a failed upload is retried alone, with the same photo', (
    tester,
  ) async {
    fillDraft(DriverVehicle.car, SignupStep.vehicleDocs);
    signup.data.documents
      ..remove(DriverDocument.license)
      ..remove(DriverDocument.vehiclePhoto);
    await open(tester);
    await tapFirst(tester, 'افتح الكاميرا');
    signup.uploader.error = offline;
    await tapText(tester, 'افتح الكاميرا');
    expect(find.text(offlineMessage), findsOneWidget);
    await tapText(tester, 'كمّل للمراجعة');
    expect(find.text('صورة العربية متترفعتش، جرّب تاني'), findsOneWidget);

    signup.uploader.error = null;
    await tapText(tester, 'جرّب تاني');
    expect(find.text(offlineMessage), findsNothing);
    expect(signup.camera.taken, hasLength(2));
    final files = [for (final (file, _) in signup.uploader.uploads) file];
    expect(files, ['photo-1.jpg', 'photo-2.jpg', 'photo-2.jpg']);
    final paths = {for (final (_, path) in signup.uploader.uploads) path};
    expect(paths, hasLength(3));
    await tapText(tester, 'كمّل للمراجعة');
    expect(find.text('كل حاجة جاهزة'), findsOneWidget);
  });

  testWidgets('shows the progress and waits for the upload', (tester) async {
    signup.data.step = SignupStep.idFront;
    signup.uploader.gate = Completer();
    await open(tester);
    await tapText(tester, 'افتح الكاميرا');
    expect(find.text('بنرفع الصورة 40%'), findsOneWidget);
    await tapText(tester, 'التالي');
    expect(find.text('استنى لحد ما وش البطاقة تترفع'), findsOneWidget);
    signup.uploader.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('اتصورت'), findsOneWidget);
  });

  testWidgets('going back from the camera and a closed camera', (tester) async {
    signup.data.step = SignupStep.selfie;
    signup.camera.isCancelled = true;
    await open(tester);
    await tapText(tester, 'افتح الكاميرا');
    expect(signup.uploader.uploads, isEmpty);
    expect(find.text('افتح الكاميرا'), findsOneWidget);

    signup.camera.error = Exception('camera_access_denied');
    await tapText(tester, 'افتح الكاميرا');
    expect(find.textContaining('الكاميرا مفتحتش'), findsOneWidget);
    expect(find.text('جرّب تاني'), findsNothing);
  });

  testWidgets('the photo that Android kept goes to its document', (
    tester,
  ) async {
    fillDraft(DriverVehicle.car, SignupStep.vehicleDocs);
    signup.data.documents.remove(DriverDocument.vehiclePhoto);
    signup.camera.lost = 'lost.jpg';
    await app.open(tester, access: AccountAccess.notDriver);
    SharedPreferences.setMockInitialValues({
      'signup_photo_$driverId': DriverDocument.vehiclePhoto.name,
    });
    await open(tester);
    expect(signup.uploader.uploads.single.$1, 'lost.jpg');
    expect(signup.uploader.uploads.single.$2, contains('/vehiclePhoto/'));
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), isEmpty);
  });

  testWidgets('a lost photo of something else is left alone', (tester) async {
    signup.camera.lost = 'bill.jpg';
    await open(tester);
    expect(signup.uploader.uploads, isEmpty);
  });

  testWidgets('the review opens what is missing and sends nothing before', (
    tester,
  ) async {
    fillDraft(DriverVehicle.motorcycle, SignupStep.review);
    signup.data
      ..plateNumber = null
      ..documents.remove(DriverDocument.idBack);
    await open(tester);
    expect(find.text('لسه فيه حاجات ناقصة'), findsOneWidget);
    expect(find.text('ناقص'), findsNWidgets(2));
    await tapText(tester, 'ابعت للتفعيل');
    expect(signup.data.submits, 0);
    expect(find.text('كمّل الحاجات الناقصة الأول'), findsOneWidget);

    await tapText(tester, 'ضهر البطاقة');
    await tapText(tester, 'افتح الكاميرا');
    await tapText(tester, 'التالي');
    expect(find.text('ناقص'), findsOneWidget);
    await tapText(tester, 'رقم اللوحة');
    await tester.enterText(find.byType(TextField), 'س 55');
    await tapText(tester, 'كمّل للمراجعة');
    expect(find.text('كل حاجة جاهزة'), findsOneWidget);
  });

  testWidgets('what the server misses is missing until it is changed', (
    tester,
  ) async {
    fillDraft(DriverVehicle.bicycle, SignupStep.review);
    signup.data.submitError = FirebaseFunctionsException(
      code: 'failed-precondition',
      message: '',
      details: {
        'reason': 'application-incomplete',
        'missing': ['selfie', 'something-new'],
      },
    );
    await open(tester);
    await tapText(tester, 'ابعت للتفعيل');
    expect(find.text('فيه حاجات ناقصة، كمّلها وابعت تاني'), findsOneWidget);
    expect(find.text('ناقص'), findsOneWidget);

    await tapText(tester, 'صورة شخصية');
    await tapText(tester, 'التالي');
    expect(find.text('خطوة 3 من 5'), findsOneWidget);
    await tapText(tester, 'افتح الكاميرا');
    await tapText(tester, 'التالي');
    signup.data.submitError = null;
    await tapText(tester, 'ابعت للتفعيل');
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);
  });

  testWidgets('a failed save says why and stays', (tester) async {
    fillDraft(DriverVehicle.onFoot, SignupStep.details);
    await open(tester);
    signup.data.error = offline;
    await tapText(tester, 'التالي');
    expect(find.text(offlineMessage), findsOneWidget);
    expect(find.text('خطوة 1 من 5'), findsOneWidget);
  });

  testWidgets('a failed send says why and can be repeated', (tester) async {
    fillDraft(DriverVehicle.onFoot, SignupStep.review);
    signup.data.submitError = offline;
    await open(tester);
    await tapText(tester, 'ابعت للتفعيل');
    expect(find.text(offlineMessage), findsOneWidget);
    signup.data.submitError = null;
    await tapText(tester, 'ابعت للتفعيل');
    expect(signup.data.submits, 2);
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);
  });

  group('after a rejection', () {
    void reject(Set<DriverDocument> documents) {
      fillDraft(DriverVehicle.car, SignupStep.review);
      signup.data
        ..status = ApplicationStatus.rejected
        ..documents = {}
        ..addDocuments([
          ...DriverDocument.personal,
          ...DriverVehicle.car.documents,
        ], uploadedAt: DateTime(2026, 12, 1))
        ..reviewedAt = DateTime(2026, 12, 2)
        ..rejection = ApplicationRejection(
          reason: 'الصورة مهزوزة',
          documents: documents,
        );
    }

    testWidgets('asks only for the rejected photos', (tester) async {
      reject({DriverDocument.idBack, DriverDocument.license});
      await open(tester);
      expect(find.text('خطوة 1 من 2 · الضهر'), findsOneWidget);
      expect(find.text('الصورة مهزوزة'), findsOneWidget);
      expect(find.text('رجوع'), findsNothing);
      await tapText(tester, 'افتح الكاميرا');
      await tapText(tester, 'التالي');

      expect(find.text('خطوة 2 من 2'), findsOneWidget);
      expect(find.text('مقبولة، مش محتاجة تتصور تاني'), findsOneWidget);
      // The plate can be corrected with its photo.
      expect(find.text('أ ب ج 1234'), findsOneWidget);
      await tapText(tester, 'كمّل للمراجعة');
      expect(find.text('محتاجين الرخصة الأول'), findsOneWidget);
      await tapText(tester, 'افتح الكاميرا');
      await tapText(tester, 'كمّل للمراجعة');

      expect(find.text('مقبولة'), findsNWidgets(3));
      await tapText(tester, 'وش البطاقة');
      expect(find.text('آخر خطوة'), findsOneWidget);
      await tapText(tester, 'ابعت للتفعيل');
      expect(signup.data.submits, 1);
      expect(find.byType(WaitingApprovalScreen), findsOneWidget);
    });

    /// Opens the review with the only rejected photo replaced.
    Future<void> openReview(WidgetTester tester) async {
      reject({DriverDocument.idBack});
      signup.data.documents[DriverDocument.idBack] = UploadedDocument(
        path: 'new',
        uploadedAt: DateTime(2026, 12, 3),
      );
      await open(tester);
      expect(find.text('آخر خطوة'), findsOneWidget);
      expect(find.textContaining('دوس عليه وعدّله'), findsOneWidget);
    }

    testWidgets('the name and the plate are corrected from the review', (
      tester,
    ) async {
      await openReview(tester);
      await tapText(tester, 'الاسم');
      expect(find.text('تعديل البيانات'), findsOneWidget);
      expect(find.text('بعد كده هنطلب منك صور المستندات'), findsNothing);
      await tester.enterText(find.byType(TextField).first, 'محمد');
      await tapText(tester, 'التالي');
      expect(signup.data.name, 'محمد أحمد');
      await tester.enterText(find.byType(TextField).first, 'محمد علي');
      await tapText(tester, 'التالي');
      expect(signup.data.name, 'محمد علي');
      expect(find.text('آخر خطوة'), findsOneWidget);

      await tapText(tester, 'رقم اللوحة');
      expect(find.text('افتح الكاميرا'), findsNothing);
      expect(find.text('صوّر تاني'), findsNothing);
      await tester.enterText(find.byType(TextField), 'أ ب ج');
      await tapText(tester, 'كمّل للمراجعة');
      expect(signup.data.plateNumber, 'أ ب ج 1234');
      await tester.enterText(find.byType(TextField), 'س ٥٥');
      await tapText(tester, 'كمّل للمراجعة');
      expect(signup.data.plateNumber, 'س 55');

      // Leaving a step changes nothing and stays in the signup.
      await tapText(tester, 'الاسم');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('آخر خطوة'), findsOneWidget);
      await tapText(tester, 'ابعت للتفعيل');
      expect(signup.data.submits, 1);
      expect(find.byType(WaitingApprovalScreen), findsOneWidget);
    });

    testWidgets('another vehicle asks for its documents', (tester) async {
      await openReview(tester);
      await tapText(tester, 'نوع التوصيل');
      await tapText(tester, 'موتوسيكل بنزين');
      await tapText(tester, 'التالي');
      expect(signup.data.vehicle, DriverVehicle.motorcycle);
      expect(signup.data.documents.keys, DriverDocument.personal);
      expect(find.text('ناقص'), findsNWidgets(3));
      await tapText(tester, 'ابعت للتفعيل');
      expect(signup.data.submits, 0);

      await tapText(tester, 'الرخصة');
      await tapFirst(tester, 'افتح الكاميرا');
      await tapText(tester, 'افتح الكاميرا');
      // A new photo can be taken again.
      expect(find.text('صوّر تاني'), findsNWidgets(2));
      await tester.enterText(find.byType(TextField), 'س 55');
      await tapText(tester, 'كمّل للمراجعة');
      expect(find.text('ناقص'), findsNothing);
      // The front of the ID card and the selfie.
      expect(find.text('مقبولة'), findsNWidgets(2));
      await tapText(tester, 'ابعت للتفعيل');
      expect(find.byType(WaitingApprovalScreen), findsOneWidget);
    });

    testWidgets('a vehicle without documents drops a rejected license', (
      tester,
    ) async {
      reject({DriverDocument.license});
      signup.data.vehicle = DriverVehicle.onFoot;
      signup.data.documents
        ..remove(DriverDocument.license)
        ..remove(DriverDocument.vehiclePhoto);
      await open(tester);
      expect(find.text('آخر خطوة'), findsOneWidget);
      expect(find.text('الرخصة'), findsNothing);
      await tapText(tester, 'ابعت للتفعيل');
      expect(signup.data.submits, 1);
    });

    testWidgets('goes on after the photos that were replaced', (tester) async {
      reject({DriverDocument.idBack, DriverDocument.selfie});
      signup.data.documents[DriverDocument.idBack] = UploadedDocument(
        path: 'new',
        uploadedAt: DateTime(2026, 12, 3),
      );
      await open(tester);
      expect(find.text('صوّر نفسك دلوقتي'), findsOneWidget);
    });
  });

  testWidgets('a sent application only waits', (tester) async {
    signup.data.status = ApplicationStatus.pending;
    await open(tester);
    expect(find.byType(SignupScreen), findsNothing);
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);
  });

  testWidgets('loads with a skeleton', (tester) async {
    signup.data.answers = false;
    await open(tester, settles: false);
    expect(find.byType(Skeleton), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    signup.data.error = offline;
    await open(tester);
    expect(find.text(offlineMessage), findsOneWidget);
    signup.data.error = null;
    await tapText(tester, 'جرّب تاني');
    expect(find.text('خطوة 1 من 5'), findsOneWidget);
  });

  testWidgets('a driver has no signup', (tester) async {
    await app.open(tester, access: AccountAccess.driver);
    await open(tester);
    expect(find.byType(SignupScreen), findsNothing);
    expect(find.byType(AppSectionScreen), findsWidgets);
  });

  test('reads an application', () {
    DriverApplication read(Map<String, dynamic>? data) =>
        DriverApplicationDto.fromMap(data, accountName: 'م', phone: '+20');

    expect(read(null).status, ApplicationStatus.draft);
    expect(read({'status': 'new-one'}).isSent, isTrue);
    final time = Timestamp.fromDate(DateTime(2026));
    final application = read({
      'name': 'محمد',
      'vehicle': 'car',
      'plateNumber': '1',
      'step': 'vehicleDocs',
      'status': 'rejected',
      'reviewedAt': time,
      'documents': {
        'idFront': {'path': 'a', 'uploadedAt': time},
        'selfie': {'path': 'b', 'uploadedAt': null},
        'license': 'broken',
        'unknown': {'path': 'c'},
      },
      'rejection': {
        'reason': 'ليه',
        'documents': ['idFront', 'selfie', 'unknown'],
      },
    });
    expect(application.vehicle, DriverVehicle.car);
    expect(application.step, SignupStep.vehicleDocs);
    expect(application.documents.keys, [
      DriverDocument.idFront,
      DriverDocument.selfie,
    ]);
    expect(application.rejection!.documents, hasLength(2));
    expect(application.hasPhoto(DriverDocument.idFront), isFalse);
    expect(application.hasPhoto(DriverDocument.selfie), isTrue);
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('every step fits a small phone, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const long = 'عبد الرحمن محمد عبد العزيز إبراهيم عبد الرحمن';
      await app.open(
        tester,
        access: AccountAccess.notDriver,
        theme: theme,
        language: language,
      );

      Future<void> check(String screen) async {
        await open(tester);
        expect(tester.takeException(), isNull, reason: screen);
        await expectLater(
          tester,
          meetsGuideline(iOSTapTargetGuideline),
          reason: screen,
        );
      }

      for (final vehicle in DriverVehicle.values) {
        for (final step in SignupStep.values) {
          fillDraft(vehicle, step);
          signup.data
            ..name = long
            ..accountName = long;
          await check('$vehicle $step');
        }
        signup.data.documents = {};
        await check('$vehicle with everything missing');
      }

      signup.uploader.error = offline;
      fillDraft(DriverVehicle.car, SignupStep.idFront);
      signup.data.documents = {};
      await open(tester);
      await tapText(tester, texts.openCamera);
      expect(tester.takeException(), isNull, reason: 'failed upload');

      signup.data
        ..status = ApplicationStatus.rejected
        ..reviewedAt = DateTime(2026)
        ..rejection = const ApplicationRejection(
          reason: '$long $long $long',
          documents: {DriverDocument.license},
        );
      await check('rejected');
    });
  }
}
