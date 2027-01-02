import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:gebha_driver/features/fleet/data/repo/shift_code_data_source_imp.dart';
import 'package:gebha_driver/features/fleet/data/repo/shift_code_repo_imp.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_code_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/fleet_login_button.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_code_field.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_fleet.dart';
import 'fakes.dart';

class _Firestore extends Fake implements FirebaseFirestore {
  /// `appConfig/fleet`. Nobody is signed in, so `appConfig/trial` is refused.
  Map<String, dynamic>? config;
  bool isOffline = false;

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _Document(this, path);
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _Document(this._firestore, this.path);

  final _Firestore _firestore;

  @override
  final String path;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    if (_firestore.isOffline) {
      throw FirebaseException(plugin: 'firestore', code: 'unavailable');
    }
    if (path != 'appConfig/fleet') {
      throw FirebaseException(plugin: 'firestore', code: 'permission-denied');
    }
    return _Snapshot(_firestore.config);
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => Stream.fromFuture(get());
}

// ignore: subtype_of_sealed_class
class _Snapshot extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this._data);

  final Map<String, dynamic>? _data;

  @override
  Map<String, dynamic>? data() => _data;
}

/// Answers like `redeemShiftCode`.
class _Functions extends Fake implements FirebaseFunctions {
  final List<String> asked = [];
  final List<Map<Object?, Object?>> sent = [];
  Object? error;

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) {
    asked.add(name);
    return _Callable(this);
  }

  @override
  HttpsCallable httpsCallableFromUri(Uri uri, {HttpsCallableOptions? options}) {
    asked.add('$uri');
    return _Callable(this);
  }
}

class _Callable extends Fake implements HttpsCallable {
  _Callable(this._functions);

  final _Functions _functions;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    _functions.sent.add(parameters as Map<Object?, Object?>);
    if (_functions.error case final error?) throw error;
    return _Result<T>(<Object?, Object?>{'token': 't1', 'shiftId': 's1'} as T);
  }
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);

  @override
  final T data;
}

class _Auth extends Fake implements FirebaseAuth {
  final List<String> tokens = [];
  bool isOffline = false;

  @override
  Future<UserCredential> signInWithCustomToken(String token) async {
    if (isOffline) throw FirebaseAuthException(code: 'network-request-failed');
    tokens.add(token);
    return _Credential();
  }
}

class _Credential extends Fake implements UserCredential {}

FirebaseFunctionsException refused(Map<String, Object?> details) =>
    FirebaseFunctionsException(
      message: 'refused',
      code: 'failed-precondition',
      details: details,
    );

void main() {
  group('the code', () {
    late _Firestore firestore;
    late _Functions functions;
    late _Auth auth;
    late CallableClient client;
    late ShiftCodeRepoImpl repo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      firestore = _Firestore()
        ..config = {
          'enabled': true,
          'functionsUrl': 'https://fleet.example.com',
        };
      functions = _Functions();
      auth = _Auth();
      client = CallableClient(
        functions,
        TrialConfig(firestore, MockClient((_) => fail('not used'))),
      );
      repo = ShiftCodeRepoImpl(
        FirebaseShiftCodeDataSource(auth, firestore, client),
      );
    });

    Future<String?> signIn([String code = 'ABCD2345']) async =>
        switch (await repo.signIn(code)) {
          Success() => null,
          AppError(:final messageError) => messageError,
        };

    test('goes to the public address, and its token signs in', () async {
      expect(await signIn(), isNull);
      expect(functions.asked, ['https://fleet.example.com/redeemShiftCode']);
      expect(functions.sent.single, {
        'code': 'ABCD2345',
        'deviceId': matches(r'^[0-9a-f]{32}$'),
        'requestId': matches(r'^[0-9a-f]{32}$'),
      });
      expect(auth.tokens, ['t1']);
    });

    test('never goes to an address without encryption', () async {
      firestore.config = {
        'enabled': true,
        'functionsUrl': 'http://fleet.example.com',
      };
      await signIn();
      expect(functions.asked, ['redeemShiftCode']);
    });

    test('keeps its request until the driver is in', () async {
      functions.error = FirebaseFunctionsException(
        message: 'lost',
        code: 'unavailable',
      );
      expect(await signIn(), contains('إنترنت'));
      functions.error = null;
      auth.isOffline = true;
      expect(await signIn(), contains('إنترنت'));
      auth.isOffline = false;
      expect(await signIn(), isNull);
      final requests = {for (final call in functions.sent) call['requestId']};
      expect(requests, hasLength(1));

      // Another code is another request, from the same phone.
      await signIn('WXYZ6789');
      expect(functions.sent.last['requestId'], isNot(requests.single));
      expect({
        for (final call in functions.sent) call['deviceId'],
      }, hasLength(1));
    });

    test('says what is wrong with it', () async {
      for (final (details, message) in [
        ({'reason': 'code-invalid', 'attemptsLeft': 3}, '3 محاولات'),
        ({'reason': 'code-invalid', 'attemptsLeft': 1}, 'محاولة واحدة'),
        ({'reason': 'code-invalid', 'attemptsLeft': 0}, 'خلصت'),
        ({'reason': 'code-invalid'}, 'مش شغال'),
        (
          {
            'reason': 'code-locked',
            'until': DateTime(2027, 1, 1, 9, 5).millisecondsSinceEpoch,
          },
          '9:05',
        ),
        ({'reason': 'code-locked'}, 'استنى'),
        ({'reason': 'service-disabled'}, 'مقفولة'),
      ]) {
        functions.error = refused(details);
        expect(await signIn(), contains(message), reason: '$details');
      }
      expect(auth.tokens, isEmpty);
    });

    test('needs the address before it is sent', () async {
      firestore.isOffline = true;
      expect(await signIn(), contains('إنترنت'));
      expect(functions.sent, isEmpty);
    });

    test('a function that ends the session tells the app', () async {
      final ends = <DateTime>[];
      client.sessionEnds.listen(ends.add);
      final url = Uri.https('fleet.example.com');
      Future<void> call() => expectLater(
        client.call('anything', const {}, requestId: 'r', server: url),
        throwsA(anything),
      );
      functions.error = refused({'reason': 'wrong-status'});
      await call();
      await pumpEventQueue();
      expect(ends, isEmpty);
      functions.error = refused({'reason': 'session-ended'});
      await call();
      await pumpEventQueue();
      expect(ends, hasLength(1));
    });

    test('the button follows the setting', () async {
      for (final (config, isShown) in [
        ({'enabled': true}, true),
        ({'enabled': false}, false),
        ({'enabled': 'true'}, false),
        (null, false),
      ]) {
        firestore.config = config;
        final result = await repo.watchEnabled().first;
        expect((result as Success<bool>).data, isShown, reason: '$config');
      }
    });
  });

  group('the screen', () {
    late DriverHarness app;

    setUp(() => app = DriverHarness());
    tearDown(serviceLocator.reset);

    Future<void> openCodeScreen(WidgetTester tester) async {
      final button = find.descendant(
        of: find.byType(FleetLoginButton),
        matching: find.byType(CustomButton),
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('the door is hidden while the service is off', (tester) async {
      await app.open(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('مناديب جبها'), findsNothing);
    });

    testWidgets('a right code signs in, and a wrong one says why', (
      tester,
    ) async {
      app.shiftCodes.enabled = const Success(true);
      await app.open(tester);
      await openCodeScreen(tester);
      expect(find.byType(ShiftCodeScreen), findsOneWidget);

      CustomButton button() =>
          tester.widget(find.widgetWithText(CustomButton, 'ادخل الوردية'));
      await tester.enterText(find.byType(TextField), 'abcd234');
      await tester.pump();
      expect(find.text('ABCD-234'), findsOneWidget);
      expect(button().onTap, isNull);

      await tester.enterText(find.byType(TextField), 'wxyz-6789');
      await tester.pump();
      await tapText(tester, 'ادخل الوردية');
      expect(find.text('الكود مش شغال'), findsOneWidget);
      expect(find.byType(ShiftCodeScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField), ' abcd-2345 ');
      await tester.pump();
      await tapText(tester, 'ادخل الوردية');
      expect(app.shiftCodes.codes, ['WXYZ6789', FakeShiftCodeRepo.rightCode]);
      expect(app.session.access, AccountAccess.fleetDriver);
      expect(find.byType(ShiftScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(ShiftCodeScreen), findsNothing);
    });

    testWidgets('a letter in the middle of the code can be corrected', (
      tester,
    ) async {
      app.shiftCodes.enabled = const Success(true);
      await app.open(tester);
      await openCodeScreen(tester);
      await tester.showKeyboard(find.byType(ShiftCodeField));
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'ABX-CD234',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      await tester.pump();
      final value = tester
          .widget<TextField>(find.byType(TextField))
          .controller!
          .value;
      expect(value.text, 'ABXC-D234');
      expect(value.selection.baseOffset, 3);
    });

    for (final (theme, language) in screenVariants) {
      testWidgets('fits at 320 px, ${theme.name} $language', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        app.shiftCodes.enabled = const Success(true);
        app.session.endMessage = 'دخولك على الموبايل ده انتهى';
        await app.open(tester, theme: theme, language: language);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await openCodeScreen(tester);
        expect(find.byType(ShiftCodeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      });
    }
  });
}
