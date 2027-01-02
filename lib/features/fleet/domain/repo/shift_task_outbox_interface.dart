import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';

/// Keeps the tasks of a shift and the expense being filled in, in the folder of
/// the shift, which `ShiftOutbox` empties when the session ends.
abstract interface class ShiftTaskOutbox {
  /// The oldest first.
  Future<List<ShiftTask>> readAll(String shiftId);

  Future<void> add(ShiftTask task);

  /// Saves progress. False when the task is not there any more.
  Future<bool> update(ShiftTask task);

  /// Removes it with its photos.
  Future<void> remove(ShiftTask task);

  Future<ExpenseDraft> readDraft(String shiftId);
  Future<void> saveDraft(String shiftId, ExpenseDraft draft);

  /// Without its photos, which belong to a task now.
  Future<void> clearDraft(String shiftId);

  /// Copies a photo of the camera in, and returns its name.
  Future<String> keepPhoto(
    String shiftId, {
    required String id,
    required String filePath,
  });

  /// The path of a photo now, or null when the file is gone.
  Future<String?> pathOf(String shiftId, TaskPhoto photo);
}
