import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';

/// The rules accept exactly these fields.
abstract final class PresenceDto {
  /// The customer app writes a document of its own.
  static const String app = 'driver';

  static Map<String, dynamic> toMap(String userId, GeoPosition? place) => {
    FirestoreFields.userId: userId,
    FirestoreFields.app: app,
    FirestoreFields.seenAt: FieldValue.serverTimestamp(),
    if (place != null)
      FirestoreFields.location: GeoPoint(place.latitude, place.longitude),
  };
}
