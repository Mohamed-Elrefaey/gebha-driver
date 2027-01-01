import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

abstract interface class ShiftTaskDataSource {
  Future<UploadProof> upload(
    TaskPhoto photo, {
    required String shiftId,
    required String filePath,
  });

  Future<void> send(ShiftTask task);
}
