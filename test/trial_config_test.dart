import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/photos/trial_photos.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Firestore extends Fake implements FirebaseFirestore {
  Map<String, dynamic>? data;

  /// The code that a read from the server fails with.
  String? failure;

  /// The copy on the phone.
  Map<String, dynamic>? onPhone;
  bool isFromCache = false;
  int reads = 0;

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) {
    expect(path, 'appConfig/trial');
    return _Document(this);
  }
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _Document(this._firestore);

  final _Firestore _firestore;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    if (options?.source == Source.cache) {
      if (_firestore.onPhone == null) {
        throw FirebaseException(plugin: 'firestore', code: 'unavailable');
      }
      return _Snapshot(_firestore.onPhone, _Metadata(true));
    }
    _firestore.reads++;
    if (_firestore.failure case final code?) {
      throw FirebaseException(plugin: 'firestore', code: code);
    }
    return _Snapshot(_firestore.data, _Metadata(_firestore.isFromCache));
  }
}

// ignore: subtype_of_sealed_class
class _Snapshot extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this._data, this.metadata);

  final Map<String, dynamic>? _data;

  @override
  final SnapshotMetadata metadata;

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() => _data;
}

class _Metadata extends Fake implements SnapshotMetadata {
  _Metadata(this.isFromCache);

  @override
  final bool isFromCache;
}

class _Functions extends Fake implements FirebaseFunctions {
  Object? asked;
  Duration? timeout;

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) {
    asked = name;
    timeout = options?.timeout;
    return _Callable();
  }

  @override
  HttpsCallable httpsCallableFromUri(Uri uri, {HttpsCallableOptions? options}) {
    asked = '$uri';
    timeout = options?.timeout;
    return _Callable();
  }
}

class _Callable extends Fake implements HttpsCallable {
  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async =>
      _Result<T>(<Object?, Object?>{} as T);
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);

  @override
  final T data;
}

void main() {
  late _Firestore firestore;
  late _Functions functions;
  late List<String> requests;
  late http.Client client;
  late TrialConfig trial;

  setUp(() {
    firestore = _Firestore();
    functions = _Functions();
    requests = [];
    client = MockClient((request) async {
      requests.add('${request.url}');
      return http.Response.bytes([1], 200);
    });
    trial = TrialConfig(firestore, client);
  });

  Future<void> callQuote() => CallableClient(
    functions,
    trial,
  ).call('quoteOrder', const {}, requestId: 'r');

  test('without the document the app uses Cloud Functions', () async {
    await callQuote();
    expect(functions.asked, 'quoteOrder');
    expect(functions.timeout, callableTimeout);
    await trial.wake();
    expect(requests, isEmpty);
    expect(firestore.reads, 1);
  });

  test(
    'with it the calls go to the trial server, which wakes slowly',
    () async {
      firestore.data = {'functionsUrl': 'https://trial.example.com'};
      await trial.wake();
      expect(requests, ['https://trial.example.com']);
      await callQuote();
      expect(functions.asked, 'https://trial.example.com/quoteOrder');
      expect(functions.timeout, trialCallableTimeout);
    },
  );

  test('an address without encryption is not used', () async {
    firestore.data = {'functionsUrl': 'http://trial.example.com'};
    await callQuote();
    expect(functions.asked, 'quoteOrder');
  });

  test('a failed read is tried again at the next use', () async {
    firestore.failure = 'permission-denied';
    expect((await trial.settings()).cloudinary, isNull);
    firestore
      ..failure = null
      ..data = {'cloudinaryCloud': 'c', 'cloudinaryPreset': 'p'};
    expect((await trial.settings()).cloudinary, (cloud: 'c', preset: 'p'));
  });

  test('without a connection the copy on the phone is used', () async {
    firestore
      ..failure = 'unavailable'
      ..onPhone = {'cloudinaryCloud': 'c', 'cloudinaryPreset': 'p'};
    expect((await trial.settings()).cloudinary, (cloud: 'c', preset: 'p'));
  });

  test('without a copy too, nothing goes to Firebase by mistake', () async {
    firestore.failure = 'unavailable';
    await expectLater(
      callQuote(),
      throwsA(
        isA<FirebaseException>().having((e) => e.code, 'code', 'unavailable'),
      ),
    );
    expect(functions.asked, isNull);
    final photos = TrialPhotos(trial, client, () => fail('Storage was used'));
    final result = await guardApi('getPhoto', () => photos.getPhoto('a.jpg'));
    expect((result as AppError).type, AppErrorType.noInternet);
    // The app opens anyway.
    await trial.wake();
  });

  test('an old copy without the document is not kept', () async {
    firestore.isFromCache = true;
    await callQuote();
    expect(functions.asked, 'quoteOrder');
    firestore
      ..isFromCache = false
      ..data = {'functionsUrl': 'https://trial.example.com'};
    await callQuote();
    expect(functions.asked, 'https://trial.example.com/quoteOrder');
  });

  test('the photos are where the document says', () async {
    final photos = TrialPhotos(
      trial,
      client,
      () => throw const FileSystemException('Storage'),
    );
    await expectLater(photos.getPhoto('a/b.jpg'), throwsException);

    firestore.data = {'cloudinaryCloud': 'c', 'cloudinaryPreset': 'p'};
    trial = TrialConfig(firestore, client);
    await TrialPhotos(
      trial,
      client,
      () => throw const FileSystemException('Storage'),
    ).getPhoto('a/b.jpg');
    expect(requests, ['https://res.cloudinary.com/c/image/upload/a/b.jpg']);
  });
}
