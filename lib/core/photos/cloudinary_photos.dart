import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'photo_uploader.dart';

/// Keeps the photos while the project is tried out. Firebase Storage takes over
/// with Blaze, see `docs/handoff.md` of the gebha repo. Whoever has the link of a photo sees it.
///
/// A failed connection is a [http.ClientException], and an answer that refuses the
/// photo is a [CloudinaryException].
///
/// A photo's public id is its Storage path without `.jpg`, so moving the files
/// changes no document.
class CloudinaryPhotos implements PhotoUploader {
  const CloudinaryPhotos(
    this._client, {
    required this.cloud,
    required this.preset,
  });

  static const Duration _uploadTimeout = Duration(seconds: 60);

  final http.Client _client;
  final String cloud;

  /// Unsigned, so the app needs no secret.
  final String preset;

  static String _idOf(String path) => path.replaceFirst(RegExp(r'\.jpg$'), '');

  @override
  Future<void> upload({
    required String filePath,
    required String storagePath,
    void Function(double progress)? onProgress,
  }) async {
    Future<http.Response> send() => _send(filePath, storagePath, onProgress);
    http.Response response;
    try {
      response = await send();
    } on http.ClientException {
      // A weak network often drops one connection only. The same id again never
      // makes a second photo.
      response = await send();
    }
    if (response.statusCode != 200) {
      throw CloudinaryException(response.statusCode, response.body);
    }
    // The settings of the preset can change the id, and then nobody finds it.
    if (jsonDecode(response.body) case {'public_id': final saved}
        when saved == _idOf(storagePath)) {
      return;
    }
    throw const FormatException('The photo was saved under another name');
  }

  Future<http.Response> _send(
    String filePath,
    String storagePath,
    void Function(double progress)? onProgress,
  ) async {
    final id = _idOf(storagePath);
    final request =
        _Upload(
            Uri.https('api.cloudinary.com', '/v1_1/$cloud/image/upload'),
            onProgress,
          )
          ..fields.addAll({
            'upload_preset': preset,
            'public_id': id,
            'asset_folder': id.substring(0, id.lastIndexOf('/')),
          })
          ..files.add(await http.MultipartFile.fromPath('file', filePath));
    return _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(_uploadTimeout);
  }

  /// Deleting needs a signature, which only a server can make. The old file
  /// stays until the move to Storage.
  @override
  Future<void> delete(String storagePath) async {}

  Future<Uint8List> download(String storagePath) async {
    final response = await _client.get(
      Uri.https('res.cloudinary.com', '/$cloud/image/upload/$storagePath'),
    );
    if (response.statusCode != 200) {
      throw CloudinaryException(response.statusCode, 'No photo');
    }
    return response.bodyBytes;
  }
}

/// The server was reached, and answered with an error.
class CloudinaryException implements Exception {
  const CloudinaryException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'Cloudinary answered $statusCode: $message';
}

class _Upload extends http.MultipartRequest {
  _Upload(Uri url, this._onProgress) : super('POST', url);

  final void Function(double progress)? _onProgress;

  @override
  http.ByteStream finalize() {
    final total = contentLength;
    var sent = 0;
    return http.ByteStream(
      super.finalize().map((bytes) {
        sent += bytes.length;
        _onProgress?.call(sent / total);
        return bytes;
      }),
    );
  }
}
