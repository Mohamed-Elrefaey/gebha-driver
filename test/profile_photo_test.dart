import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/account/data/repo/account_data_source_imp.dart';
import 'package:gebha_driver/features/account/data/repo/account_repo_imp.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:http/http.dart' show ClientException;
import 'package:material_ui/material_ui.dart';

import 'fake_signup.dart';
import 'fakes.dart';

const path = 'users/driver/photo/p1.jpg';

class _User extends Fake implements User {
  @override
  String get uid => 'driver';
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  User get currentUser => _User();
}

/// Holds `users/driver`, which only a transaction changes.
class _Firestore extends Fake implements FirebaseFirestore {
  Map<String, dynamic> user = {'name': 'محمد'};

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    expect(path, 'users');
    return _Users();
  }

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) => handler(_Transaction(this));
}

// ignore: subtype_of_sealed_class
class _Users extends Fake implements CollectionReference<Map<String, dynamic>> {
  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    expect(path, 'driver');
    return _Document();
  }
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {}

class _Transaction extends Fake implements Transaction {
  _Transaction(this._firestore);

  final _Firestore _firestore;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async => _Snapshot(_firestore.user) as DocumentSnapshot<T>;

  @override
  Transaction set<T>(
    DocumentReference<T> documentReference,
    T data, [
    SetOptions? options,
  ]) {
    expect(options?.merge, isTrue);
    final user = {..._firestore.user};
    for (final MapEntry(:key, :value) in (data as Map).entries) {
      value is FieldValue ? user.remove(key) : user['$key'] = value;
    }
    _firestore.user = user;
    return this;
  }
}

// ignore: subtype_of_sealed_class
class _Snapshot extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this._data);

  final Map<String, dynamic> _data;

  @override
  Map<String, dynamic> data() => _data;
}

void main() {
  group('the photo in the database', () {
    late _Firestore firestore;
    late FakePhotoCamera camera;
    late FakePhotoUploader uploader;
    late AccountRepoImpl repo;

    setUp(() {
      firestore = _Firestore();
      camera = FakePhotoCamera();
      uploader = FakePhotoUploader();
      repo = AccountRepoImpl(
        FirebaseAccountDataSource(_Auth(), firestore, camera, uploader),
      );
    });

    test('a new one takes the place of the old, and nothing else', () async {
      firestore.user['photo'] = path;
      expect(await repo.setPhoto('me.jpg'), isA<Success<void>>());
      final (file, saved) = uploader.uploads.single;
      expect(file, 'me.jpg');
      expect(saved, matches(r'^users/driver/photo/[\w-]{1,64}\.jpg$'));
      expect(firestore.user, {'name': 'محمد', 'photo': saved});
      expect(uploader.deleted, [path]);
    });

    test('removing it leaves the rest', () async {
      firestore.user['photo'] = path;
      await repo.removePhoto();
      expect(firestore.user, {'name': 'محمد'});
      expect(uploader.deleted, [path]);
    });

    test('a failed upload changes nothing and says why', () async {
      firestore.user['photo'] = path;
      uploader.error = ClientException('Connection reset');
      final result = await repo.setPhoto('me.jpg');
      expect((result as AppError).messageError, texts.errorNoInternet);
      expect(firestore.user['photo'], path);

      uploader.error = Exception('refused');
      final refused = await repo.setPhoto('me.jpg');
      expect((refused as AppError).messageError, texts.errorSavePhoto);
    });

    test('a camera or gallery that does not open says which', () async {
      camera.error = Exception('closed');
      for (final (fromGallery, message) in [
        (true, texts.errorOpenGallery),
        (false, texts.errorOpenCamera),
      ]) {
        final result = await repo.takePhoto(fromGallery: fromGallery);
        expect((result as AppError).messageError, message);
      }
    });
  });

  group('the form of the details', () {
    late DriverHarness app;

    setUp(() => app = DriverHarness());
    tearDown(() async {
      AppToast.hide();
      await serviceLocator.reset();
    });

    void have(String? photo) => app.account.profile = Success(
      DriverProfile(name: 'محمد', phone: '+201001234567', photo: photo),
    );

    Future<void> open(WidgetTester tester) async {
      await app.open(tester, access: AccountAccess.driver);
      await tapText(tester, 'حسابي');
      expect(find.text('ضيف صورتك'), findsNothing);
      await tapText(tester, 'تعديل بياناتي');
    }

    testWidgets('without a photo it shows the initial, and adds one', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('م'), findsOneWidget);
      expect(find.text('شيل الصورة'), findsNothing);

      app.account.photoGate = Completer();
      await tapText(tester, 'ضيف صورتك');
      await tester.tap(find.text('اختار من الصور'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(app.account.photoActions, ['gallery', 'me.jpg']);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      app.account.photoGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('going back from the camera changes nothing', (tester) async {
      app.account.picked = const Success(null);
      await open(tester);
      await tapText(tester, 'ضيف صورتك');
      await tapText(tester, 'صوّر بالكاميرا');
      expect(app.account.photoActions, ['camera']);
    });

    testWidgets('a photo is shown, and can be removed', (tester) async {
      have(path);
      await open(tester);
      // In the account, and in the form.
      expect(app.photos.loaded, [path, path]);
      expect(find.text('م'), findsNothing);
      await tapText(tester, 'شيل الصورة');
      expect(app.account.photoActions, ['removed']);
    });

    testWidgets('a failure is told, and it can be tried again', (tester) async {
      app.account.photoResult = const AppError('النت فصل');
      await open(tester);
      await tapText(tester, 'ضيف صورتك');
      await tester.tap(find.text('صوّر بالكاميرا'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('النت فصل'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      AppToast.hide();
      await tapText(tester, 'ضيف صورتك');
      expect(find.text('صوّر بالكاميرا'), findsOneWidget);
    });

    testWidgets('a photo that does not load leaves the initial', (
      tester,
    ) async {
      have(path);
      app.photos.error = 'فشل';
      await open(tester);
      expect(find.text('م'), findsOneWidget);
    });

    for (final (theme, language) in screenVariants) {
      testWidgets('it fits 320 px, ${theme.name} $language', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        have(path);
        await app.open(
          tester,
          access: AccountAccess.driver,
          theme: theme,
          language: language,
        );
        await tapText(tester, texts.tabAccount);
        await tapText(tester, texts.editProfile);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await tapText(tester, texts.changeProfilePhoto);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      });
    }
  });
}
