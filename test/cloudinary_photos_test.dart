import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/photos/cloudinary_photos.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const path = 'orders/o1/chat/p1.jpg';
  late File file;
  late http.Request sent;

  CloudinaryPhotos photos(http.Response Function() answer) => CloudinaryPhotos(
    MockClient((request) async {
      sent = request;
      return answer();
    }),
    cloud: 'cloud',
    preset: 'preset',
  );

  setUp(() async {
    final folder = await Directory.systemTemp.createTemp('photos');
    addTearDown(() => folder.delete(recursive: true));
    file = File('${folder.path}/a.jpg')..writeAsBytesSync([1, 2, 3]);
  });

  test('a photo is uploaded under its Storage path', () async {
    final progress = <double>[];
    await photos(
      () => http.Response(jsonEncode({'public_id': 'orders/o1/chat/p1'}), 200),
    ).upload(filePath: file.path, storagePath: path, onProgress: progress.add);
    expect(
      sent.url.toString(),
      'https://api.cloudinary.com/v1_1/cloud/image/upload',
    );
    final body = latin1.decode(sent.bodyBytes);
    expect(body, contains('orders/o1/chat/p1\r\n'));
    expect(body, contains('preset'));
    expect(progress.last, 1);
  });

  test('a refusal and a changed name are errors', () async {
    for (final answer in [
      http.Response('{"error":{}}', 400),
      http.Response('{"public_id":"other"}', 200),
    ]) {
      await expectLater(
        photos(() => answer).upload(filePath: file.path, storagePath: path),
        throwsException,
      );
    }
  });

  test('a lost connection is tried once more, a refusal is not', () async {
    var tries = 0;
    var drops = 1;
    int? status;
    final photos = CloudinaryPhotos(
      MockClient((_) async {
        tries++;
        if (drops-- > 0) throw http.ClientException('Connection reset');
        return http.Response(
          '{"public_id":"orders/o1/chat/p1"}',
          status ?? 200,
        );
      }),
      cloud: 'cloud',
      preset: 'preset',
    );
    Future<ResultApi<void>> upload() => guardApi(
      'upload',
      () => photos.upload(filePath: file.path, storagePath: path),
    );

    expect(await upload(), isA<Success<void>>());
    expect(tries, 2);

    tries = 0;
    drops = 5;
    expect((await upload() as AppError).type, AppErrorType.noInternet);
    expect(tries, 2);

    tries = drops = 0;
    status = 500;
    expect((await upload() as AppError).type, AppErrorType.server);
    expect(tries, 1);
  });

  test('a photo is downloaded by its Storage path', () async {
    final bytes = await photos(() => http.Response.bytes([1, 2], 200))
        .download(path);
    expect(bytes, [1, 2]);
    expect(
      sent.url.toString(),
      'https://res.cloudinary.com/cloud/image/upload/$path',
    );
    await expectLater(
      photos(() => http.Response('', 404)).download(path),
      throwsException,
    );
  });
}
