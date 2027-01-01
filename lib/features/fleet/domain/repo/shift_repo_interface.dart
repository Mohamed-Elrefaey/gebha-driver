import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';

abstract interface class ShiftRepo {
  Stream<ResultApi<Shift>> watchShift();
  Stream<ResultApi<FleetDriver>> watchDriver();

  /// Fires when any function says that the session has ended, with the time that
  /// function was called.
  Stream<DateTime> get sessionEnds;

  /// The driver is about to hand the vehicle in. Refused with an open order.
  Future<ResultApi<void>> startReturn();

  /// The driver goes on working after all.
  Future<ResultApi<void>> cancelReturn();
}
