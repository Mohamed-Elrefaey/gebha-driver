import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';

/// Keeps the photos of a shift in the app's own folder, with the forms they belong
/// to and the work that waits for the server, one at a time for each shift.
abstract interface class ShiftOutbox {
  /// Empty when nothing was saved. A photo whose file is gone is left out.
  Future<VehicleForm> readForm(String shiftId, ShiftStage stage);

  /// Also removes the photos that were taken again.
  Future<void> saveForm(VehicleForm form);

  /// Removes a form with its photos, and its work.
  Future<void> removeForm(String shiftId, ShiftStage stage);

  /// Copies a photo of the camera in, as `{id}.jpg`, and returns that name.
  Future<String> keepPhoto(
    String shiftId, {
    required String id,
    required String filePath,
  });

  Future<ShiftWork?> read(String shiftId);

  /// In place of what the server refused. Its photos must be kept already.
  Future<void> add(ShiftWork work);

  /// Saves progress. False when the work is not there any more, because the
  /// session ended or other work took its place.
  Future<bool> update(ShiftWork work);

  /// The path of a photo now, or null when the file is gone.
  Future<String?> pathOf(ShiftWork work, ShiftPhoto photo);

  /// Removes work that arrived, with its form.
  Future<void> remove(ShiftWork work);

  /// Removes everything of every shift but [shiftId], or of all of them.
  Future<void> clear({String? except});
}
