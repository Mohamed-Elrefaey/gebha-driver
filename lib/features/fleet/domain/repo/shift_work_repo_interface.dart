import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

/// Gets a pickup or a return to the server, however long that takes.
abstract interface class ShiftWorkRepo {
  /// The work on the phone after each change, such as a photo that was uploaded.
  /// Null when it arrived or was removed.
  Stream<ShiftWork?> get changes;

  /// Keeps the work on the phone for the shift that is open now. Work that still
  /// waits there is never replaced, unless the server refused it. The photos must
  /// be kept already, and those that were uploaded stay so.
  Future<ResultApi<ShiftWork>> add({
    required ShiftStage stage,
    required int odometerKm,
    required FuelLevel fuel,
    required List<ShiftPhoto> photos,
    bool confirmedJump = false,
  });

  /// The work that is on the phone for the shift that is open now. Removes what
  /// another shift left behind.
  Future<ResultApi<ShiftWork?>> getWaiting();

  /// Sends the work on the phone, going on from where the last try stopped.
  /// Null when nothing is left to send, and the work itself when the server
  /// refused it. After an error it stays and can be sent again.
  Future<ResultApi<ShiftWork?>> send();

  /// Removes the form of [stage], its photos, and its work if the server refused
  /// it. An error while that work can still arrive.
  Future<ResultApi<void>> discard(ShiftStage stage);

  /// Removes everything, because the session ended.
  Future<ResultApi<void>> forget();
}
