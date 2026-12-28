import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';

/// Writes `orders/{id}/tracking/driver`. The rules refuse any other field.
abstract final class PositionDto {
  static Map<String, dynamic> toMap(DriverPosition position) => {
    'location': GeoPoint(position.place.latitude, position.place.longitude),
    'updatedAt': FieldValue.serverTimestamp(),
    'heading': ?position.heading,
  };
}
