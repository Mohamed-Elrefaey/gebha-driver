import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/access/data/model/driver_application_dto.dart';
import 'package:gebha_driver/features/access/data/repo/application_data_source_imp.dart';
import 'package:gebha_driver/features/access/data/repo/application_repo_imp.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/presentation/view/screens/waiting_approval_screen.dart';
import 'package:gebha_driver/features/app_section/view/app_section_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_signup.dart';
import 'fakes.dart';

const _draft = DriverApplication(status: ApplicationStatus.draft);
const _approved = DriverApplication(status: ApplicationStatus.approved);
final _pending = DriverApplication(
  status: ApplicationStatus.pending,
  submittedAt: DateTime(2026, 12, 20, 14, 5),
  documents: const {
    DocumentKind.idFront,
    DocumentKind.idBack,
    DocumentKind.selfie,
  },
);
const _reason = 'صورة وش البطاقة مش واضحة،\nصوّرها في النور.';
const _rejected = DriverApplication(
  status: ApplicationStatus.rejected,
  documents: {DocumentKind.idFront, DocumentKind.idBack, DocumentKind.selfie},
  rejectionReason: _reason,
  rejectedDocuments: {DocumentKind.idFront},
);

const _waitingTitle = 'حسابك قيد المراجعة';
const _rejectedTitle = 'مستنداتك محتاجة تعديل';

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'u1';
}

class _FakeAuth extends Fake implements FirebaseAuth {
  @override
  User? currentUser = _FakeUser();
}

class _FakeMetadata extends Fake implements SnapshotMetadata {
  _FakeMetadata(this.isFromCache);

  @override
  final bool isFromCache;
}

// ignore: subtype_of_sealed_class
class _FakeSnapshot extends Fake
    implements DocumentSnapshot<Map<String, dynamic>> {
  _FakeSnapshot(this._data, {required this.isFromCache});

  final Map<String, dynamic>? _data;
  final bool isFromCache;

  @override
  bool get exists => _data != null;
  @override
  Map<String, dynamic>? data() => _data;
  @override
  SnapshotMetadata get metadata => _FakeMetadata(isFromCache);
}

class _FakeFirestore extends Fake implements FirebaseFirestore {
  final List<String> opened = [];
  final answers = StreamController<DocumentSnapshot<Map<String, dynamic>>>();

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    opened.add(path);
    return _FakeCollection(this);
  }
}

// ignore: subtype_of_sealed_class
class _FakeCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _FakeCollection(this._firestore);

  final _FakeFirestore _firestore;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    _firestore.opened.add(path!);
    return _FakeDocument(_firestore);
  }
}

// ignore: subtype_of_sealed_class
class _FakeDocument extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _FakeDocument(this._firestore);

  final _FakeFirestore _firestore;

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    expect(includeMetadataChanges, isTrue);
    return _firestore.answers.stream;
  }
}

void main() {
  late DriverHarness app;

  setUp(() {
    app = DriverHarness();
    SignupHarness();
  });
  tearDown(serviceLocator.reset);

  String? topRoute() {
    String? name;
    app.navigation.navigatorKey.currentState!.popUntil((route) {
      name = route.settings.name;
      return true;
    });
    return name;
  }

  Future<void> openWith(WidgetTester tester, DriverApplication application) {
    app.application.application = Success(application);
    return app.open(tester, access: AccountAccess.notDriver);
  }

  testWidgets('a missing or draft application opens the signup', (
    tester,
  ) async {
    await openWith(tester, _draft);
    expect(topRoute(), AppRoutes.signup);

    // Every step saves the draft again, which changes nothing here.
    app.application.change(_draft);
    await tester.pumpAndSettle();
    app.navigation.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(topRoute(), AppRoutes.waitingApproval);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    await tapText(tester, 'كمّل التسجيل');
    expect(topRoute(), AppRoutes.signup);
  });

  testWidgets('sending the application closes the signup and waits', (
    tester,
  ) async {
    await openWith(tester, _draft);
    expect(app.push.requests, 0, reason: 'nothing to wait for yet');
    app.application.change(_pending);
    await tester.pumpAndSettle();
    expect(topRoute(), AppRoutes.waitingApproval);
    expect(find.text(_waitingTitle), findsOneWidget);
    expect(app.push.requests, 1);
  });

  testWidgets('the waiting screen says what was sent and what comes next', (
    tester,
  ) async {
    await openWith(tester, _pending);
    for (final text in [
      _waitingTitle,
      'مستنداتك وصلت · هنبلغك أول ما نخلص',
      'قيد المراجعة',
      'المراجعة عادة بتاخد لحد 24 ساعة',
      'استلمنا مستنداتك',
      'خلص',
      'مراجعة الفريق',
      'شغال دلوقتي',
      'تفعيل الحساب',
      'بعد المراجعة',
      'وش البطاقة',
      'ضهر البطاقة',
      'صورة شخصية',
      'تسجيل الخروج',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.textContaining('2:05'), findsOneWidget);
    expect(find.text('مرفوع'), findsNWidgets(3));
    expect(find.text('الرخصة'), findsNothing);
    expect(find.textContaining('الدعم'), findsNothing);
  });

  testWidgets('a rejection shows at once, with the reason as written', (
    tester,
  ) async {
    await openWith(tester, _pending);
    app.application.change(_rejected);
    await tester.pumpAndSettle();
    expect(find.text(_waitingTitle), findsNothing);
    expect(find.text(_rejectedTitle), findsOneWidget);
    expect(find.text('الحساب مش هيتفعل لحد ما تصلحها'), findsOneWidget);
    expect(find.text(_reason), findsOneWidget);
    // One is the card's title.
    expect(find.text('مرفوض'), findsNWidgets(2));
    expect(find.text('مقبول'), findsNWidgets(2));
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    await tapText(tester, 'صلّح وابعت تاني');
    expect(topRoute(), AppRoutes.signup);
    // A new photo is saved while the application is still rejected.
    app.application.change(_rejected);
    await tester.pumpAndSettle();
    expect(topRoute(), AppRoutes.signup);
    app.application.change(_pending);
    await tester.pumpAndSettle();
    expect(topRoute(), AppRoutes.waitingApproval);
    expect(find.text(_waitingTitle), findsOneWidget);
  });

  testWidgets('an approval opens home without signing in again', (
    tester,
  ) async {
    await openWith(tester, _pending);
    app.session.onServer = AccountAccess.driver;
    app.application.change(_approved);
    await tester.pumpAndSettle();
    expect(find.byType(AppSectionScreen), findsOneWidget);
    expect(find.byType(WaitingApprovalScreen), findsNothing);
    final context = tester.element(find.byType(AppSectionScreen));
    expect(Navigator.of(context).canPop(), isFalse);
  });

  testWidgets('waits for a role that comes after the approval', (tester) async {
    await openWith(tester, _pending);
    final before = app.session.refreshes;
    app.application.change(_approved);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Skeleton), findsOneWidget);
    // The same document again does not start over.
    app.application.change(_approved);
    app.session.onServer = AccountAccess.driver;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(AppSectionScreen), findsOneWidget);
    expect(app.session.refreshes, before + 2);
  });

  testWidgets('gives up on a late role after a few tries, with a retry', (
    tester,
  ) async {
    await openWith(tester, _pending);
    final before = app.session.refreshes;
    app.application.change(_approved);
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 2));
    }
    await tester.pumpAndSettle();
    expect(app.session.refreshes, before + 4);
    expect(find.textContaining('لسه بيتفعّل'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    app.session.onServer = AccountAccess.driver;
    await tapText(tester, 'جرّب تاني');
    expect(find.byType(AppSectionScreen), findsOneWidget);
  });

  testWidgets('an approval that changes meanwhile is not followed', (
    tester,
  ) async {
    await openWith(tester, _pending);
    app.application.change(_approved);
    await tester.pump(const Duration(seconds: 1));
    app.application.change(_rejected);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text(_rejectedTitle), findsOneWidget);
  });

  testWidgets('offline it says so, and goes on by itself or with a retry', (
    tester,
  ) async {
    const offline = AppError<DriverApplication>(
      'مفيش إنترنت',
      type: AppErrorType.noInternet,
    );
    app.application.application = offline;
    await app.open(tester, access: AccountAccess.notDriver);
    expect(find.text('مفيش إنترنت'), findsOneWidget);
    expect(topRoute(), AppRoutes.waitingApproval);
    app.application.change(_pending);
    await tester.pumpAndSettle();
    expect(find.text(_waitingTitle), findsOneWidget);

    app.application.send(offline);
    await tester.pumpAndSettle();
    app.application.application = const Success(_rejected);
    await tapText(tester, 'جرّب تاني');
    expect(find.text(_rejectedTitle), findsOneWidget);

    // The approval arrives but the token does not.
    app.session.error = 'مفيش نت للتفعيل';
    app.application.change(_approved);
    await tester.pumpAndSettle();
    expect(find.text('مفيش نت للتفعيل'), findsOneWidget);
  });

  testWidgets('an account disabled during the review leaves for login', (
    tester,
  ) async {
    await openWith(tester, _pending);
    app.session.onServer = AccountAccess.signedOut;
    app.application.send(
      const AppError('مش مسموح', type: AppErrorType.unauthorized),
    );
    await tester.pumpAndSettle();
    expect(find.text('مش مسموح'), findsNothing);

    app.session.end('الحساب ده موقوف');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('الحساب ده موقوف'), findsOneWidget);
    expect(app.push.isRegistered, isFalse);
  });

  testWidgets('a driver never waits for the application', (tester) async {
    app.application.application = null;
    await app.open(tester, access: AccountAccess.driver);
    expect(find.byType(AppSectionScreen), findsOneWidget);
    expect(app.application.watches, 0);

    // The guard also keeps the signup for those who are not drivers.
    app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.signup);
    await tester.pumpAndSettle();
    expect(topRoute(), AppRoutes.home);
  });

  for (final (theme, language) in screenVariants) {
    testWidgets('every state fits a small screen, ${theme.name} $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      app.application.application = null;
      app.session.access = AccountAccess.notDriver;
      await app.start(tester, theme: theme, language: language);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Skeleton), findsOneWidget);
      expect(tester.takeException(), isNull);

      Future<void> check(String state) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: state);
        await expectLater(
          tester,
          meetsGuideline(iOSTapTargetGuideline),
          reason: state,
        );
        await expectLater(
          tester,
          meetsGuideline(textContrastGuideline),
          reason: state,
        );
      }

      app.application.change(_pending);
      await check('pending');
      app.application.change(
        DriverApplication(
          status: ApplicationStatus.rejected,
          documents: DocumentKind.values.toSet(),
          rejectedDocuments: const {DocumentKind.license},
          rejectionReason: 'الرخصة منتهية ومحتاجين صورة أوضح. ' * 8,
        ),
      );
      await check('rejected');
      app.application.send(const AppError('مفيش إنترنت'));
      await check('error');
      app.application.change(_draft);
      await tester.pumpAndSettle();
      app.navigation.navigatorKey.currentState!.pop();
      await check('draft');
    });
  }

  group('the document', () {
    test('is read as the server writes it', () {
      expect(DriverApplicationDto.fromMap(null).status, _draft.status);
      expect(
        DriverApplicationDto.fromMap({'step': 'selfie'}).status,
        ApplicationStatus.draft,
      );
      final sent = Timestamp.fromDate(DateTime(2026, 12, 28));
      final application = DriverApplicationDto.fromMap({
        'status': 'rejected',
        'submittedAt': sent,
        'documents': {
          'selfie': {'path': 'a'},
          'idFront': {'path': 'b'},
          'later': {'path': 'c'},
        },
        'rejection': {
          'reason': _reason,
          'documents': ['selfie', 'later'],
        },
      });
      expect(application.status, ApplicationStatus.rejected);
      expect(application.submittedAt, sent.toDate());
      expect(application.documents, {
        DocumentKind.idFront,
        DocumentKind.selfie,
      });
      expect(application.rejectionReason, _reason);
      expect(application.rejectedDocuments, {DocumentKind.selfie});

      // The vehicle was changed: its rejected license is gone, and nobody has
      // accepted the new photo of it.
      Map<String, Object> at(int day) => {
        'path': 'a',
        'uploadedAt': Timestamp.fromDate(DateTime(2026, 12, day)),
      };
      Map<String, Object> changed(String status) => {
        'status': status,
        'reviewedAt': Timestamp.fromDate(DateTime(2026, 12, 2)),
        'documents': {'selfie': at(1), 'vehiclePhoto': at(3)},
        'rejection': {
          'reason': _reason,
          'documents': ['license'],
        },
      };
      final corrected = DriverApplicationDto.fromMap(changed('rejected'));
      expect(corrected.documents, {DocumentKind.selfie});
      expect(corrected.rejectedDocuments, isEmpty);
      expect(
        DriverApplicationDto.fromMap(changed('pending')).documents,
        hasLength(2),
      );
      expect(
        () => DriverApplicationDto.fromMap({'status': 'new'}),
        throwsFormatException,
      );
    });

    test('that is only missing from the cache is not a draft', () async {
      final firestore = _FakeFirestore();
      final repo = ApplicationRepoImpl(
        FirebaseApplicationDataSource(_FakeAuth(), firestore),
      );
      final results = <ResultApi<DriverApplication>>[];
      final subscription = repo.watchApplication().listen(results.add);
      expect(firestore.opened, ['drivers', 'u1']);
      firestore.answers
        ..add(_FakeSnapshot(null, isFromCache: true))
        ..add(_FakeSnapshot(null, isFromCache: false))
        ..add(_FakeSnapshot({'status': 'pending'}, isFromCache: true));
      await pumpEventQueue();
      expect(
        results.first,
        isA<AppError<DriverApplication>>().having(
          (error) => error.type,
          'type',
          AppErrorType.noInternet,
        ),
      );
      expect(
        [
          for (final result in results)
            if (result case Success(:final data)) data.status,
        ],
        [ApplicationStatus.draft, ApplicationStatus.pending],
      );
      await subscription.cancel();
    });
  });
}
