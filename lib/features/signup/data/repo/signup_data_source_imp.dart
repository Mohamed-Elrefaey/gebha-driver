import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/signup/data/model/driver_application_dto.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SignupDataSource)
class FirebaseSignupDataSource implements SignupDataSource {
  const FirebaseSignupDataSource(this._auth, this._firestore, this._functions);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _functions;

  User get _user =>
      _auth.currentUser ??
      (throw FirebaseAuthException(code: 'user-not-found'));

  @override
  String get userId => _user.uid;

  DocumentReference<Map<String, dynamic>> get _application =>
      _firestore.collection(FirestoreCollections.drivers).doc(userId);

  @override
  Stream<DriverApplication> watchApplication() async* {
    final user = _user;
    yield* _application.snapshots().map(
      (snapshot) => DriverApplicationDto.fromMap(
        snapshot.data(),
        accountName: user.displayName ?? '',
        phone: user.phoneNumber ?? '',
      ),
    );
  }

  @override
  Future<void> saveStep(SignupStep step) =>
      _save({FirestoreFields.step: step.name});

  @override
  Future<void> saveName(String name) => _save({FirestoreFields.name: name});

  @override
  Future<void> saveVehicle(DriverVehicle vehicle) => _save({
    FirestoreFields.vehicle: vehicle.name,
    FirestoreFields.plateNumber: FieldValue.delete(),
    FirestoreFields.documents: {
      DriverDocument.license.name: FieldValue.delete(),
      DriverDocument.vehiclePhoto.name: FieldValue.delete(),
    },
  });

  @override
  Future<void> savePlateNumber(String plateNumber) =>
      _save({FirestoreFields.plateNumber: plateNumber});

  @override
  Future<void> saveDocument(DriverDocument document, String path) => _save({
    FirestoreFields.documents: {
      document.name: {
        FirestoreFields.path: path,
        FirestoreFields.uploadedAt: FieldValue.serverTimestamp(),
      },
    },
  });

  /// Merging also keeps the entries of `documents` that [fields] leaves out.
  Future<void> _save(Map<String, Object?> fields) => _application.set({
    ...fields,
    FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  @override
  Future<void> submit() => _functions.call(
    'submitDriverApplication',
    const {},
    requestId: newRequestId(),
  );
}
