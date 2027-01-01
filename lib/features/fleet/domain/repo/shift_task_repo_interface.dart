import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';

/// Gets an expense, a request or an emergency to the server, once, however long
/// that takes.
abstract interface class ShiftTaskRepo {
  /// Fires after each change of what is on the phone.
  Stream<void> get changes;

  Future<ResultApi<List<ShiftTask>>> getAll();

  /// Keeps [task] on the phone for the shift that is open now, under a new
  /// request id.
  Future<ResultApi<void>> add(ShiftTask task);

  /// Sends what can still be sent, the oldest first. After an error everything
  /// stays and can be sent again.
  Future<ResultApi<void>> send();

  /// Removes a task that the server refused, with its photos.
  Future<ResultApi<void>> remove(String requestId);

  /// Sends a task again whose reading the driver says is right.
  Future<ResultApi<void>> confirmJump(String requestId);

  Future<ResultApi<ExpenseDraft>> openDraft();
  Future<ResultApi<void>> saveDraft(ExpenseDraft draft);

  /// Null when the driver went back.
  Future<ResultApi<TaskPhoto?>> takePhoto(ExpensePhotoKind kind);

  /// The photo that was taken when Android closed the app, or null.
  Future<ResultApi<TaskPhoto?>> takeLostPhoto();
}
