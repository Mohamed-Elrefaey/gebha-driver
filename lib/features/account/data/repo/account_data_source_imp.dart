import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/account/data/model/driver_profile_dto.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/domain/repo/account_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccountDataSource)
class FirebaseAccountDataSource implements AccountDataSource {
  const FirebaseAccountDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<DriverProfile?> watchProfile() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);
    return _firestore
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .snapshots()
        .map(
          (snapshot) => DriverProfileDto.fromMap(
            snapshot.data(),
            authName: user.displayName ?? '',
            phone: user.phoneNumber ?? '',
          ),
        );
  }

  @override
  Future<void> setNewOrders({required bool isOn}) => _firestore
      .collection(FirestoreCollections.users)
      .doc(_auth.currentUser!.uid)
      .set(
        DriverProfileDto.newOrdersToMap(isOn: isOn),
        SetOptions(merge: true),
      );
}
