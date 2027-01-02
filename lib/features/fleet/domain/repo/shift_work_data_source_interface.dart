import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

abstract interface class ShiftWorkDataSource {
  /// Uploads a photo to the private place that the server chose for its id. There
  /// is no other way to upload it: these photos must never have an open link.
  Future<UploadProof> upload(
    ShiftPhoto photo, {
    required String shiftId,
    required String filePath,
  });

  /// Tells the server about the work. All its photos must be uploaded.
  Future<void> confirm(ShiftWork work);
}
