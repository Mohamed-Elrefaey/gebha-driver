import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/access/data/model/driver_application_dto.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/domain/repo/application_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ApplicationDataSource)
class FirebaseApplicationDataSource implements ApplicationDataSource {
  const FirebaseApplicationDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<DriverApplication> watchApplication() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();
    return _firestore
        .collection(FirestoreCollections.drivers)
        .doc(user.uid)
        // The metadata tells when the server confirms that there is none.
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          // Offline, a document that was never read looks like a missing one.
          if (!snapshot.exists && snapshot.metadata.isFromCache) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
            );
          }
          return DriverApplicationDto.fromMap(snapshot.data());
        });
  }
}
