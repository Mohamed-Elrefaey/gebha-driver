import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

/// The names are the values of `status` in `shifts/{id}`.
enum ShiftStatus {
  awaitingPickup,
  active,
  returning,
  settling,
  closed,
  cancelled;

  /// What the driver photographs the vehicle for now.
  ShiftStage? get stage => switch (this) {
    awaitingPickup => ShiftStage.pickup,
    returning => ShiftStage.handIn,
    _ => null,
  };
}

/// What the driver drives, as it was when the shift was made.
class ShiftVehicle {
  const ShiftVehicle({this.type, required this.model, this.plateNumber});

  /// Null for a type that this version does not know.
  final DriverVehicle? type;
  final String model;
  final String? plateNumber;
}

/// The one shift that the driver signed in for.
class Shift {
  const Shift({
    required this.id,
    required this.status,
    required this.driverName,
    required this.vehicle,
    this.isMySession = true,
    this.lastOdometerKm,
    this.startKm,
    this.startedAt,
    this.hasEmergency = false,
  });

  final String id;
  final ShiftStatus status;
  final String driverName;
  final ShiftVehicle vehicle;

  /// False once the server says that another phone took the shift over.
  final bool isMySession;

  /// Of the vehicle, before this shift.
  final int? lastOdometerKm;

  /// What the driver read at the pickup.
  final int? startKm;
  final DateTime? startedAt;

  /// One that the management has not closed yet. No new order comes until then.
  final bool hasEmergency;
}
