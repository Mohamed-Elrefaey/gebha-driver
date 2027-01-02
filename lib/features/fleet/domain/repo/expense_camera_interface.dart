import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';

/// The camera, for the photos of an expense.
abstract interface class ExpenseCamera {
  /// Null when the driver went back.
  Future<String?> take(String shiftId, ExpensePhotoKind kind);

  Future<(ExpensePhotoKind, String, DateTime)?> takeLost(String shiftId);
}
