import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

abstract final class ShiftDto {
  /// A status that is not known throws, because nothing true can be shown.
  ///
  /// The copy on the phone can be from the session before this one, so only the
  /// server tells which session the shift has now.
  static Shift fromMap(
    String id,
    Map<String, dynamic>? map, {
    required String sessionId,
    required bool isFromPhone,
  }) {
    if (map == null) throw const FormatException('The shift does not exist');
    final status = ShiftStatus.values.asNameMap()[map[FirestoreFields.status]];
    if (status == null) throw const FormatException('Unknown shift status');
    final vehicle = switch (map[FirestoreFields.vehicle]) {
      final Map<String, dynamic> vehicle => vehicle,
      _ => const <String, dynamic>{},
    };
    return Shift(
      id: id,
      status: status,
      driverName: map['driverName'] as String? ?? '',
      vehicle: ShiftVehicle(
        type: DriverVehicle.values.asNameMap()[vehicle[FirestoreFields.type]],
        model: vehicle['model'] as String? ?? '',
        plateNumber: vehicle[FirestoreFields.plateNumber] as String?,
      ),
      isMySession: isFromPhone || map['sessionId'] == sessionId,
      lastOdometerKm: (map['lastOdometerKm'] as num?)?.toInt(),
      startKm: (map['startKm'] as num?)?.toInt(),
      startedAt: (map['startedAt'] as Timestamp?)?.toDate(),
      hasEmergency: map['emergencyId'] != null,
    );
  }
}

abstract final class FleetDriverDto {
  static FleetDriver fromMap(Map<String, dynamic>? map) => FleetDriver(
    phone: map?[FirestoreFields.phone] as String? ?? '',
    licenseExpiry: switch (map?['licenseExpiry']) {
      final Timestamp time => time.toDate(),
      // A day, `YYYY-MM-DD`.
      final String day => DateTime.tryParse(day),
      _ => null,
    },
  );
}
