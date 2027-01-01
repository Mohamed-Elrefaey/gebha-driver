import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

/// Photos straight from the camera, never from the gallery.
abstract interface class VehiclePhotoDataSource {
  /// The path of the photo, or null when the driver went back.
  Future<String?> take(String shiftId, ShiftStage stage, ShiftPhotoKind kind);

  /// What was being taken for this form when Android closed the app, and when the
  /// camera opened for it.
  Future<(ShiftPhotoKind, String, DateTime)?> takeLost(
    String shiftId,
    ShiftStage stage,
  );
}
