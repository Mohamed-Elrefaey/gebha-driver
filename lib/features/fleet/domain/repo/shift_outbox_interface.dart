import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

/// Keeps the work of a shift and its photos in the app's own folder, one at a
/// time for each shift.
abstract interface class ShiftOutbox {
  Future<ShiftWork?> read(String shiftId);

  /// Copies the photos in first, and returns the work with their new names.
  Future<ShiftWork> add(ShiftWork work);

  /// Saves progress. False when the work is not there any more, because the
  /// session ended or other work took its place. Give [replaces] when the work
  /// gets a new request id: it is the one that is there now.
  Future<bool> update(ShiftWork work, {String? replaces});

  /// The path of a photo now, or null when the file is gone.
  Future<String?> pathOf(ShiftWork work, ShiftPhoto photo);

  Future<void> remove(ShiftWork work);

  /// Removes the work of every shift but [shiftId], or of all of them.
  Future<void> clear({String? except});
}
