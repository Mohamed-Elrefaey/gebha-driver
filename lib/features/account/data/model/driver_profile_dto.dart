import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';

/// Reads `users/{uid}`.
abstract final class DriverProfileDto {
  /// Firebase Auth's [authName] is used when the document has no name.
  static DriverProfile fromMap(
    Map<String, dynamic>? data, {
    required String authName,
    required String phone,
  }) => DriverProfile(
    name: switch (data?[FirestoreFields.name]) {
      final String name when name.isNotEmpty => name,
      _ => authName,
    },
    phone: phone,
  );
}
