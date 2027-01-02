import 'dart:convert';

import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/photos/cloudinary_photos.dart'
    show CloudinaryException;
import 'package:gebha_driver/features/fleet/data/model/shift_work_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_data_source_interface.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftWorkDataSource)
class FirebaseShiftWorkDataSource implements ShiftWorkDataSource {
  const FirebaseShiftWorkDataSource(this._client, this._http);

  static const Duration _uploadTimeout = Duration(seconds: 60);

  final CallableClient _client;
  final http.Client _http;

  /// Asks for a new signature each time, because one ends after a while.
  @override
  Future<UploadProof> upload(
    ShiftPhoto photo, {
    required String shiftId,
    required String filePath,
  }) async {
    final place = await _client.call('createFleetPhotoUpload', {
      'photoId': photo.id,
      'purpose': 'shift',
      'targetId': shiftId,
    }, requestId: photo.id);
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
    final response = await _http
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

  @override
  Future<void> confirm(ShiftWork work) => _client.call(
    switch (work.stage) {
      ShiftStage.pickup => 'confirmPickup',
      ShiftStage.handIn => 'confirmReturn',
    },
    ShiftWorkDto.toServer(work),
    requestId: work.requestId,
  );
}
