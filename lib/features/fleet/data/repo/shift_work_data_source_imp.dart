import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_upload.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_work_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_data_source_interface.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftWorkDataSource)
class FirebaseShiftWorkDataSource implements ShiftWorkDataSource {
  const FirebaseShiftWorkDataSource(this._client, this._http);

  final CallableClient _client;
  final http.Client _http;

  @override
  Future<UploadProof> upload(
    ShiftPhoto photo, {
    required String shiftId,
    required String filePath,
  }) => uploadFleetPhoto(
    _client,
    _http,
    photoId: photo.id,
    shiftId: shiftId,
    filePath: filePath,
  );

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
