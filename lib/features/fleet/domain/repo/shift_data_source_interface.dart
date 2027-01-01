import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';

abstract interface class ShiftDataSource {
  /// The shift of this session, live, also from the copy on the phone.
  Stream<Shift> watchShift();
  Stream<FleetDriver> watchDriver();

  /// Fires when a function says that the session has ended, with the time the
  /// function was called.
  Stream<DateTime> get sessionEnds;

  Future<void> startReturn();
  Future<void> cancelReturn();
}
