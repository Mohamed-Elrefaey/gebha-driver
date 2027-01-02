import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';

/// The form that the driver fills in at the vehicle, kept on the phone.
abstract interface class VehicleFormRepo {
  /// What was saved of it, or an empty one.
  Future<ResultApi<VehicleForm>> open(ShiftStage stage);

  Future<ResultApi<void>> save(VehicleForm form);

  /// Opens the camera, and keeps the photo on the phone at once. Null when the
  /// driver went back.
  Future<ResultApi<ShiftPhoto?>> takePhoto(
    ShiftStage stage,
    ShiftPhotoKind kind,
  );

  /// The photo of this form that was taken when Android closed the app, or null.
  Future<ResultApi<ShiftPhoto?>> takeLostPhoto(ShiftStage stage);
}
