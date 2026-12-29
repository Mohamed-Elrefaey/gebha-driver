import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
