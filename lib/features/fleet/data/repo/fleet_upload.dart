import 'dart:convert';

import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/photos/cloudinary_photos.dart'
    show CloudinaryException;
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:http/http.dart' as http;

const Duration _uploadTimeout = Duration(seconds: 60);

/// Puts a photo of a shift in the private place that the server signs. It asks
/// for a new signature each time, because one ends after a while.
Future<UploadProof> uploadFleetPhoto(
  CallableClient client,
  http.Client httpClient, {
  required String photoId,
  required String shiftId,
  required String filePath,
}) async {
  final place = await client.call('createFleetPhotoUpload', {
    'photoId': photoId,
    'purpose': 'shift',
    'targetId': shiftId,
  }, requestId: photoId);
  final url = Uri.parse(place['url'] as String);
  if (!url.isScheme('https')) {
    throw const FormatException('The address of the upload is not https');
  }
  final request = http.MultipartRequest('POST', url)
    ..fields.addAll({
      for (final MapEntry(:key, :value) in (place['fields'] as Map).entries)
        '$key': '$value',
    })
    ..files.add(await http.MultipartFile.fromPath('file', filePath));
  final response = await httpClient
      .send(request)
      .then(http.Response.fromStream)
      .timeout(_uploadTimeout);
  if (response.statusCode != 200) {
    // Without the answer, which can repeat what was signed.
    throw CloudinaryException(response.statusCode, 'The upload was refused');
  }
  final saved = jsonDecode(response.body) as Map<String, dynamic>;
  return UploadProof(
    path: place[FirestoreFields.path] as String,
    version: (saved['version'] as num).toInt(),
    signature: saved['signature'] as String,
  );
}
