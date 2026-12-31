import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';

/// Reads and writes `users/{uid}`.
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
    // The server also takes anything but false as yes.
    wantsNewOrders: switch (data?[FirestoreFields.notificationPreferences]) {
      final Map<String, dynamic> preferences =>
        preferences[FirestoreFields.newOrders] != false,
      _ => true,
    },
    photo: switch (data?[FirestoreFields.photo]) {
      final String path when path.isNotEmpty => path,
      _ => null,
    },
  );

  /// Only this choice, to be merged: the customer app keeps others beside it.
  static Map<String, dynamic> newOrdersToMap({required bool isOn}) => {
    FirestoreFields.notificationPreferences: {FirestoreFields.newOrders: isOn},
  };
}
