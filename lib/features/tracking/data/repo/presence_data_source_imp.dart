import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/tracking/data/model/presence_dto.dart';
import 'package:gebha_driver/features/tracking/domain/repo/presence_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PresenceDataSource)
class FirestorePresenceDataSource implements PresenceDataSource {
  const FirestorePresenceDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _of(String userId) => _firestore
      .collection(FirestoreCollections.presence)
      .doc('${userId}_${PresenceDto.app}');

  @override
  Stream<String?> get users =>
      _auth.authStateChanges().map((user) => user?.uid);

  /// The whole document each time, so an old place does not stay.
  @override
  Future<void> tell(String userId, GeoPosition? place) =>
      _of(userId).set(PresenceDto.toMap(userId, place));

  @override
  Future<void> leave(String userId) => _of(userId).delete();
}
