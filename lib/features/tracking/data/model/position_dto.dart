import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';

/// Writes `orders/{id}/tracking/driver`. The rules refuse any other field.
abstract final class PositionDto {
  static Map<String, dynamic> toMap(DriverPosition position) => {
    FirestoreFields.location: GeoPoint(
      position.place.latitude,
      position.place.longitude,
    ),
    FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    FirestoreFields.heading: ?position.heading,
  };
}
