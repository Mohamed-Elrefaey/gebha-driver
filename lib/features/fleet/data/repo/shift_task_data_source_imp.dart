import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_task_dto.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_upload.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_data_source_interface.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftTaskDataSource)
class FirebaseShiftTaskDataSource implements ShiftTaskDataSource {
  const FirebaseShiftTaskDataSource(this._client, this._http);

  final CallableClient _client;
  final http.Client _http;

  @override
  Future<UploadProof> upload(
    TaskPhoto photo, {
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
  Future<void> send(ShiftTask task) => _client.call(
    ShiftTaskDto.function(task.kind),
    ShiftTaskDto.toServer(task),
    requestId: task.requestId,
  );
}
