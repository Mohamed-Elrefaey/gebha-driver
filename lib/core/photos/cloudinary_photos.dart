import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'photo_uploader.dart';

/// Keeps the photos while the project is tried out. Firebase Storage takes over
/// with Blaze, see `docs/handoff.md` of the gebha repo. Whoever has the link of a photo sees it.
///
/// A photo's public id is its Storage path without `.jpg`, so moving the files
/// changes no document.
class CloudinaryPhotos implements PhotoUploader {
  const CloudinaryPhotos(
    this._client, {
    this.cloud = _cloud,
    this.preset = _preset,
  });

  static const String _cloud = String.fromEnvironment('CLOUDINARY_CLOUD');
  static const String _preset = String.fromEnvironment('CLOUDINARY_PRESET');

  /// A build without both names uses Firebase Storage.
  static const bool isOn = _cloud != '' && _preset != '';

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
    final response = await _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(_uploadTimeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Cloudinary answered ${response.statusCode}: ${response.body}',
      );
    }
    // The settings of the preset can change the id, and then nobody finds it.
    if (jsonDecode(response.body) case {'public_id': final saved}
        when saved == id) {
      return;
    }
    throw const FormatException('The photo was saved under another name');
  }

  Future<Uint8List> download(String storagePath) async {
    final response = await _client.get(
      Uri.https('res.cloudinary.com', '/$cloud/image/upload/$storagePath'),
    );
    if (response.statusCode != 200) {
      throw http.ClientException('The photo gave ${response.statusCode}');
    }
    return response.bodyBytes;
  }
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
