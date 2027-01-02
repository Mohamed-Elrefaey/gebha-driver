import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/core/session/fleet_session.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:gebha_driver/features/fleet/data/repo/shift_outbox_imp.dart';
import 'package:gebha_driver/features/fleet/data/repo/shift_work_data_source_imp.dart';
import 'package:gebha_driver/features/fleet/data/repo/shift_work_repo_imp.dart';
import 'package:gebha_driver/features/fleet/data/repo/vehicle_form_repo_imp.dart';
import 'package:gebha_driver/features/fleet/data/repo/vehicle_photo_data_source_imp.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_fleet.dart';
import 'fakes.dart';

class _Outbox extends DeviceShiftOutbox {
  const _Outbox(this._home);

  final Directory _home;

  @override
  Future<Directory> home() async => _home;
}

class _Session extends FakeSession {
  String? shiftId = 's1';

  @override
  FleetSession? get fleet => switch (shiftId) {
    final id? => FleetSession(shiftId: id, sessionId: 'n1'),
    null => null,
  };
}

/// Does each request once, however many times it comes, like the server.
class _Server implements ShiftWorkDataSource {
  /// The photos that were uploaded, in order, with the uploads that failed.
  final List<String> uploads = [];
  final List<ShiftWork> calls = [];
  final Set<String> done = {};

  /// Runs before the answer to an upload or to the work.
  FutureOr<void> Function(String id)? onUpload;
  FutureOr<void> Function(ShiftWork work)? onConfirm;

  /// The server does the work, but the phone never hears.
  bool losesAnswer = false;

  @override
  Future<UploadProof> upload(
    ShiftPhoto photo, {
    required String shiftId,
    required String filePath,
  }) async {
    uploads.add(photo.id);
    expect(File(filePath).existsSync(), isTrue);
    await onUpload?.call(photo.id);
    return UploadProof(path: 'fleet/${photo.id}', version: 7, signature: 's');
  }

  @override
  Future<void> confirm(ShiftWork work) async {
    calls.add(work);
    await onConfirm?.call(work);
    done.add(work.requestId);
    if (losesAnswer) throw http.ClientException('lost');
  }
}

FirebaseFunctionsException refused(Map<String, Object?> details) =>
    FirebaseFunctionsException(
      message: 'refused',
      code: 'failed-precondition',
      details: details,
    );

void main() {
  late Directory home;
  late _Session session;
  late _Server server;
  late ShiftWorkRepoImpl repo;

  Directory folderOf(String shiftId) =>
      Directory('${home.path}/fleet_outbox/$shiftId');

  setUp(() async {
    home = await Directory.systemTemp.createTemp('home');
    addTearDown(() => home.delete(recursive: true));
    session = _Session();
    server = _Server();
    repo = ShiftWorkRepoImpl(session, _Outbox(home), server);
  });

  /// Closing the app keeps only what is on the disk.
  void reopen() => repo = ShiftWorkRepoImpl(session, _Outbox(home), server);

  String keep(String id) {
    File('${folderOf(session.shiftId ?? 's1').path}/$id.jpg')
      ..createSync(recursive: true)
      ..writeAsStringSync(id);
    return '$id.jpg';
  }

  /// Photos that are kept for the shift already.
  List<ShiftPhoto> take([List<String> ids = const ['p1', 'p2']]) => [
    for (final (index, id) in ids.indexed)
      ShiftPhoto(
        id: id,
        kind: ShiftPhotoKind.values[index],
        file: keep(id),
        takenAt: DateTime(2027, 1, 1, 9, index),
        location: index == 0 ? const GeoPosition(30.46, 31.18) : null,
      ),
  ];

  Future<ResultApi<ShiftWork>> add({
    ShiftStage stage = ShiftStage.pickup,
    List<String> ids = const ['p1', 'p2'],
    int odometerKm = 44710,
    bool confirmedJump = false,
  }) => repo.add(
    stage: stage,
    odometerKm: odometerKm,
    fuel: FuelLevel.half,
    photos: take(ids),
    confirmedJump: confirmedJump,
  );

  Future<ShiftWork?> waiting() async =>
      (await repo.getWaiting() as Success<ShiftWork?>).data;

  Future<ShiftWork?> send() async =>
      (await repo.send() as Success<ShiftWork?>).data;

  group('the queue', () {
    test('sends the photos and then the work, and removes them', () async {
      await add();
      expect(await send(), isNull);
      expect(server.uploads, ['p1', 'p2']);
      final work = server.calls.single;
      expect(work.shiftId, 's1');
      expect(work.stage, ShiftStage.pickup);
      expect(work.photos.map((photo) => photo.proof?.path), [
        'fleet/p1',
        'fleet/p2',
      ]);
      expect(folderOf('s1').existsSync(), isFalse);
      expect(await send(), isNull);
      expect(server.calls, hasLength(1));
    });

    test('goes on after the app was closed', () async {
      server.onUpload = (id) {
        if (id == 'p2') throw http.ClientException('offline');
      };
      await add();
      expect((await repo.send() as AppError).type, AppErrorType.noInternet);
      final before = await waiting();
      expect(server.calls, isEmpty);

      reopen();
      final after = await waiting();
      expect(after?.requestId, before?.requestId);
      expect(after?.odometerKm, 44710);
      expect(after?.fuel, FuelLevel.half);
      expect(after?.photos.first.location, const GeoPosition(30.46, 31.18));
      expect(after?.photos.last.takenAt, DateTime(2027, 1, 1, 9, 1));

      server.onUpload = null;
      expect(await send(), isNull);
      // The first photo is not uploaded again.
      expect(server.uploads, ['p1', 'p2', 'p2']);
      expect(server.calls.single.requestId, before?.requestId);
    });

    test(
      'keeps its request while answers are lost, so it is done once',
      () async {
        server.losesAnswer = true;
        await add();
        expect(await repo.send(), isA<AppError<ShiftWork?>>());
        reopen();
        expect(await repo.send(), isA<AppError<ShiftWork?>>());
        expect(await waiting(), isNotNull);
        server.losesAnswer = false;
        expect(await send(), isNull);
        expect(server.calls, hasLength(3));
        expect(server.done, hasLength(1));
        expect(server.uploads, ['p1', 'p2']);
      },
    );

    test('has one try at a time', () async {
      final gate = Completer<void>();
      server.onConfirm = (_) => gate.future;
      await add();
      final tries = [repo.send(), repo.send()];
      await pumpEventQueue();
      gate.complete();
      await Future.wait(tries);
      expect(server.calls, hasLength(1));
      expect(server.uploads, ['p1', 'p2']);
    });

    test('does not take other work while one waits', () async {
      await add();
      final first = await waiting();
      expect(
        await add(stage: ShiftStage.handIn, ids: ['p3']),
        isA<AppError<ShiftWork>>(),
      );
      expect((await waiting())?.requestId, first?.requestId);
      expect(await repo.discard(ShiftStage.pickup), isA<AppError<void>>());
      expect(await waiting(), isNotNull);
      await send();
      expect(await add(stage: ShiftStage.handIn, ids: ['p3']), isA<Success>());
    });

    test('belongs to one shift', () async {
      await add();
      session.shiftId = 's2';
      reopen();
      expect(await send(), isNull);
      expect(server.calls, isEmpty);
      expect(await waiting(), isNull);
      expect(folderOf('s1').existsSync(), isFalse);

      session.shiftId = null;
      expect((await add() as AppError).type, AppErrorType.unauthorized);
    });

    test('stops when the session ends in the middle', () async {
      await add();
      server.onUpload = (_) => repo.forget();
      expect(await send(), isNull);
      expect(server.uploads, ['p1']);
      expect(server.calls, isEmpty);
      // What was going on does not bring the folder back.
      expect(Directory('${home.path}/fleet_outbox').existsSync(), isFalse);

      await add();
      server.onUpload = (id) {
        if (id == 'p2') session.shiftId = 's2';
      };
      expect(await send(), isNull);
      expect(server.calls, isEmpty);
    });

    test(
      'waits for the driver after a refusal, and sends the correction',
      () async {
        await add();
        server.onConfirm = (_) =>
            throw refused({'reason': 'odometer-jump', 'lastKm': 44000});
        final answer = await send();
        expect(answer?.refusal, WorkRefusal.odometerJump);
        expect(answer?.lastKm, 44000);
        reopen();
        expect((await send())?.refusal, WorkRefusal.odometerJump);
        expect(server.calls, hasLength(1));

        server.onConfirm = null;
        await add(odometerKm: 44720, confirmedJump: true);
        expect((await waiting())?.refusal, isNull);
        expect(await send(), isNull);
        final [first, second] = server.calls;
        expect(second.odometerKm, 44720);
        expect(second.confirmedJump, isTrue);
        // Other values are another request, but the photos stay.
        expect(second.requestId, isNot(first.requestId));
        expect(server.uploads, ['p1', 'p2']);
      },
    );

    test('uploads the photos again only when the server refused one', () async {
      await add();
      server.onConfirm = (_) => throw refused({'reason': 'invalid-input'});
      await send();
      server.onConfirm = null;
      await add();
      expect(await send(), isNull);
      // With the same ids, which get the first photos back.
      expect(server.uploads, ['p1', 'p2', 'p1', 'p2']);
    });

    test('says how far it got', () async {
      final sent = <int?>[];
      final subscription = repo.changes.listen(
        (work) => sent.add(work?.sentPhotos),
      );
      addTearDown(subscription.cancel);
      await add();
      await send();
      await pumpEventQueue();
      expect(sent, [0, 1, 2, null]);
    });

    test('tells a refusal from what another try gets past', () async {
      for (final (reason, refusal) in [
        ('odometer-low', WorkRefusal.odometerLow),
        ('photo-missing', WorkRefusal.photoMissing),
        ('wrong-status', WorkRefusal.shiftChanged),
        ('invalid-input', WorkRefusal.invalid),
        ('open-order', null),
        ('photos-unavailable', null),
        ('service-disabled', null),
        ('session-ended', null),
      ]) {
        await repo.forget();
        await add();
        server.onConfirm = (_) => throw refused({'reason': reason});
        final result = await repo.send();
        expect(
          result,
          refusal == null
              ? isA<AppError<ShiftWork?>>()
              : isA<Success<ShiftWork?>>(),
          reason: reason,
        );
        expect((await waiting())?.refusal, refusal, reason: reason);
      }
      await repo.forget();
      await add();
      server.onConfirm = (_) =>
          throw refused({'reason': 'photo-missing', 'kind': 'left'});
      expect((await send())?.missing, ShiftPhotoKind.left);
    });

    test('new work takes the place of refused work', () async {
      await add();
      server.onConfirm = (_) => throw refused({'reason': 'wrong-status'});
      await send();
      server.onConfirm = null;
      await add(stage: ShiftStage.handIn, ids: ['p3']);
      expect(await send(), isNull);
      expect(server.calls.last.stage, ShiftStage.handIn);
    });

    test('a photo that is gone is asked for again', () async {
      await add();
      File('${folderOf('s1').path}/p2.jpg').deleteSync();
      final refused = await send();
      expect(refused?.refusal, WorkRefusal.photoMissing);
      expect(refused?.missing, ShiftPhotoKind.fuel);
      expect(server.calls, isEmpty);
    });

    test('a broken file does not stop the driver', () async {
      await add();
      File('${folderOf('s1').path}/work.json').writeAsStringSync('{"a":');
      expect(await waiting(), isNull);
      expect(await add(), isA<Success<ShiftWork>>());
    });
  });

  group('the form', () {
    late _Camera camera;
    late VehicleFormRepoImpl forms;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      camera = _Camera(home);
      forms = VehicleFormRepoImpl(
        session,
        _Outbox(home),
        DeviceVehiclePhotoDataSource(camera),
      );
    });

    Future<VehicleForm> open([ShiftStage stage = ShiftStage.pickup]) async =>
        (await forms.open(stage) as Success<VehicleForm>).data;

    Future<VehicleForm> shoot(VehicleForm form, ShiftPhotoKind kind) async {
      final taken = await forms.takePhoto(form.stage, kind);
      final next = form.withPhoto((taken as Success<ShiftPhoto?>).data!);
      await forms.save(next);
      return next;
    }

    Set<String> files() => {
      for (final file in folderOf('s1').listSync()) file.uri.pathSegments.last,
    };

    test('is kept with its photos while the app is closed', () async {
      var form = await open();
      expect(form.photos, isEmpty);
      form = await shoot(form, ShiftPhotoKind.odometer);
      await forms.save(form.withOdometer(44710).withFuel(FuelLevel.half));
      // The phone empties the folder of the camera whenever it wants.
      camera.empty();

      final again = await open();
      expect(again.odometerKm, 44710);
      expect(again.fuel, FuelLevel.half);
      final photo = again.photos.single;
      expect(photo.kind, ShiftPhotoKind.odometer);
      expect(File('${again.folder}/${photo.file}').existsSync(), isTrue);
      expect((await open(ShiftStage.handIn)).photos, isEmpty);
    });

    test('a photo that is taken again replaces the first one', () async {
      final first = await shoot(await open(), ShiftPhotoKind.front);
      final second = await shoot(first, ShiftPhotoKind.front);
      expect(second.photos.single.id, isNot(first.photos.single.id));
      expect(files(), {'pickup.json', second.photos.single.file});
    });

    test('a photo whose file is gone is asked for again', () async {
      final form = await shoot(await open(), ShiftPhotoKind.front);
      File('${form.folder}/${form.photos.single.file}').deleteSync();
      expect((await open()).photos, isEmpty);
    });

    test('goes with its work once that arrived, and no other form', () async {
      final pickup = await shoot(await open(), ShiftPhotoKind.odometer);
      final handIn = await shoot(
        await open(ShiftStage.handIn),
        ShiftPhotoKind.place,
      );
      await repo.add(
        stage: ShiftStage.pickup,
        odometerKm: 44710,
        fuel: FuelLevel.half,
        photos: pickup.photos,
      );
      await send();
      expect(files(), {'handIn.json', handIn.photos.single.file});
    });

    test('a return that starts again has no old photos', () async {
      await shoot(await open(ShiftStage.handIn), ShiftPhotoKind.place);
      expect(await repo.discard(ShiftStage.handIn), isA<Success<void>>());
      expect(folderOf('s1').existsSync(), isFalse);
      expect((await open(ShiftStage.handIn)).photos, isEmpty);
    });

    test('nothing is written after the session ended', () async {
      final form = await open();
      session.shiftId = null;
      await forms.save(form.withOdometer(1));
      expect(
        await forms.takePhoto(ShiftStage.pickup, ShiftPhotoKind.fuel),
        isA<AppError<ShiftPhoto?>>(),
      );
      session.shiftId = 's1';
      // It ends while the camera is open.
      camera.onTake = () => session.shiftId = 's2';
      final taken = await forms.takePhoto(
        ShiftStage.pickup,
        ShiftPhotoKind.fuel,
      );
      expect((taken as Success<ShiftPhoto?>).data, isNull);
      expect(Directory('${home.path}/fleet_outbox').existsSync(), isFalse);
    });

    test('a photo is found after Android closed the app', () async {
      final openedAt = DateTime(2027, 1, 1, 9);
      Future<void> leave(String shiftId, ShiftStage stage) async {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setStringList('fleet_photo', [
          shiftId,
          stage.name,
          'back',
          '${openedAt.millisecondsSinceEpoch}',
        ]);
        camera.lost = camera.shoot();
      }

      Future<ShiftPhoto?> lost() async => (await forms.takeLostPhoto(
        ShiftStage.pickup,
      ) as Success<ShiftPhoto?>).data;

      expect(await lost(), isNull);
      await leave('s1', ShiftStage.pickup);
      final photo = await lost();
      expect(photo?.kind, ShiftPhotoKind.back);
      expect(photo?.takenAt, openedAt);
      expect(files(), {photo!.file});
      expect(await lost(), isNull);

      // Never in another shift or stage.
      await leave('s0', ShiftStage.pickup);
      expect(await lost(), isNull);
      await leave('s1', ShiftStage.handIn);
      expect(await lost(), isNull);
      // And nothing is remembered once the camera closed.
      await forms.takePhoto(ShiftStage.pickup, ShiftPhotoKind.fuel);
      camera.lost = camera.shoot();
      expect(await lost(), isNull);
    });
  });

  group('the private upload', () {
    late _Functions functions;
    late List<http.BaseRequest> posts;
    late List<String> bodies;
    late http.Response answer;
    late FirebaseShiftWorkDataSource source;

    setUp(() {
      functions = _Functions();
      posts = [];
      bodies = [];
      answer = http.Response(
        jsonEncode({'public_id': 'fleet/p1', 'version': 12, 'signature': 'ok'}),
        200,
      );
      final client = MockClient((request) async {
        posts.add(request);
        bodies.add(latin1.decode(request.bodyBytes));
        return answer;
      });
      source = FirebaseShiftWorkDataSource(
        CallableClient(functions, TrialConfig(_Firestore(), client)),
        client,
      );
    });

    Future<UploadProof> upload() {
      final photo = take(['p1']).single;
      return source.upload(
        photo,
        shiftId: 's1',
        filePath: '${folderOf('s1').path}/${photo.file}',
      );
    }

    test('goes only to the place that the server signed', () async {
      final proof = await upload();
      final (name, asked) = functions.calls.single;
      expect(name, 'createFleetPhotoUpload');
      expect(asked, {'photoId': 'p1', 'purpose': 'shift', 'targetId': 's1'});
      expect('${posts.single.url}', 'https://photos.example.com/upload');
      expect(posts.single.method, 'POST');
      for (final part in [
        'name="type"',
        'authenticated',
        'name="file"',
        '99',
      ]) {
        expect(bodies.single, contains(part));
      }
      expect(proof.path, 'fleet/p1');
      expect(proof.version, 12);
      expect(proof.signature, 'ok');
    });

    test('never falls back to another place', () async {
      functions.error = refused({'reason': 'photos-unavailable'});
      await expectLater(upload(), throwsA(isA<FirebaseFunctionsException>()));
      expect(posts, isEmpty);

      functions
        ..error = null
        ..url = 'http://photos.example.com/upload';
      await expectLater(upload(), throwsFormatException);
      expect(posts, isEmpty);

      functions.url = 'https://photos.example.com/upload';
      answer = http.Response('no', 401);
      await expectLater(upload(), throwsException);
      expect(posts, hasLength(1));
    });

    test('the work is sent as the contract says', () async {
      const proof = UploadProof(path: 'fleet/p1', version: 12, signature: 'ok');
      final photo = take(['p1']).single.copyWith(proof: proof);
      ShiftWork work(ShiftStage stage, {bool confirmedJump = false}) =>
          ShiftWork(
            requestId: 'r1',
            shiftId: 's1',
            stage: stage,
            odometerKm: 44710,
            fuel: FuelLevel.threeQuarters,
            takenAt: DateTime.fromMillisecondsSinceEpoch(5000),
            photos: [photo],
            confirmedJump: confirmedJump,
          );
      await source.confirm(work(ShiftStage.pickup));
      await source.confirm(work(ShiftStage.handIn, confirmedJump: true));
      final [(pickup, sent), (handIn, sentLast)] = functions.calls;
      expect(pickup, 'confirmPickup');
      expect(sent, {
        'requestId': 'r1',
        'odometerKm': 44710,
        'fuel': 'threeQuarters',
        'takenAt': 5000,
        'photos': [
          {
            'photoId': 'p1',
            'kind': 'odometer',
            'takenAt': photo.takenAt.millisecondsSinceEpoch,
            'location': {'latitude': 30.46, 'longitude': 31.18},
            'path': 'fleet/p1',
            'version': 12,
            'signature': 'ok',
          },
        ],
      });
      expect(handIn, 'confirmReturn');
      expect(sentLast['confirmedJump'], isTrue);
    });
  });

  group('the screen', () {
    late DriverHarness app;

    setUp(() => app = DriverHarness());
    tearDown(serviceLocator.reset);

    final work = ShiftWork(
      requestId: 'r1',
      shiftId: 's1',
      stage: ShiftStage.pickup,
      odometerKm: 44710,
      fuel: FuelLevel.half,
      takenAt: DateTime(2027),
      photos: const [],
    );
    const waitingTitle = 'صورك محفوظة على الموبايل';

    testWidgets('sends what was left, and tries until it arrives', (
      tester,
    ) async {
      app.shiftWork
        ..waiting = work
        ..answers.add(const AppError('مفيش إنترنت'));
      await app.open(tester, access: AccountAccess.fleetDriver);
      expect(find.text(waitingTitle), findsOneWidget);
      expect(app.shiftWork.sends, 1);
      await tester.pump(ShiftWorkCubit.retryEvery);
      await tester.pumpAndSettle();
      expect(app.shiftWork.sends, 2);
      expect(find.text(waitingTitle), findsNothing);
      await tester.pump(ShiftWorkCubit.retryEvery);
      expect(app.shiftWork.sends, 2);
    });

    testWidgets('an ended session removes the work', (tester) async {
      app.shiftWork
        ..waiting = work
        ..answers.add(const AppError('مفيش إنترنت'));
      await app.open(tester, access: AccountAccess.fleetDriver);
      await app.session.end('اتقفلت');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(app.shiftWork.forgets, 1);
      await tester.pump(ShiftWorkCubit.retryEvery);
      expect(app.shiftWork.sends, 1);
    });

    for (final (theme, language) in screenVariants) {
      testWidgets(
        'says why work was refused at 320 px, ${theme.name} $language',
        (tester) async {
          tester.view.physicalSize = const Size(320, 568);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final refusedWork = work.refused(
            WorkRefusal.odometerLow,
            lastKm: 45000,
          );
          app.shifts.shift = Success(
            FakeShiftRepo.shiftIn(ShiftStatus.awaitingPickup),
          );
          app.shiftWork
            ..waiting = refusedWork
            ..answers.add(Success(refusedWork));
          await app.open(
            tester,
            access: AccountAccess.fleetDriver,
            theme: theme,
            language: language,
          );
          expect(find.textContaining('45,000'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.pump(ShiftWorkCubit.retryEvery);
          expect(app.shiftWork.sends, 1);
        },
      );
    }
  });
}

/// Leaves its photos in a folder of its own.
class _Camera extends Fake implements PhotoCamera {
  _Camera(Directory home) : _folder = Directory('${home.path}/camera');

  final Directory _folder;
  int _count = 0;
  void Function()? onTake;
  String? lost;

  String shoot() => (File(
    '${_folder.path}/${_count++}.jpg',
  )..createSync(recursive: true)).path;

  void empty() => _folder.deleteSync(recursive: true);

  @override
  Future<String?> take({bool isSelfie = false}) async {
    onTake?.call();
    return shoot();
  }

  @override
  Future<String?> takeLost() async => lost;
}

/// `appConfig/trial` has nothing, so calls go to Cloud Functions.
class _Firestore extends Fake implements FirebaseFirestore {
  @override
  DocumentReference<Map<String, dynamic>> doc(String path) => _Document();
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      Future.error(
        FirebaseException(plugin: 'firestore', code: 'permission-denied'),
      );
}

class _Functions extends Fake implements FirebaseFunctions {
  final List<(String, Map<Object?, Object?>)> calls = [];
  String url = 'https://photos.example.com/upload';
  Object? error;

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) =>
      _Callable(this, name);
}

class _Callable extends Fake implements HttpsCallable {
  _Callable(this._functions, this._name);

  final _Functions _functions;
  final String _name;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    _functions.calls.add((_name, parameters as Map<Object?, Object?>));
    if (_functions.error case final error?) throw error;
    return _Result<T>(
      <Object?, Object?>{
        'path': 'fleet/p1',
        'url': _functions.url,
        'fields': <Object?, Object?>{'type': 'authenticated', 'timestamp': 99},
      } as T,
    );
  }
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);

  @override
  final T data;
}
