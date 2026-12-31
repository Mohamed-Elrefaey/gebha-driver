import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/account/data/model/driver_profile_dto.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/domain/repo/account_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccountDataSource)
class FirebaseAccountDataSource implements AccountDataSource {
  const FirebaseAccountDataSource(
    this._auth,
    this._firestore,
    this._camera,
    this._uploader,
  );

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final PhotoCamera _camera;
  final PhotoUploader _uploader;

  DocumentReference<Map<String, dynamic>> _document(User user) =>
      _firestore.collection(FirestoreCollections.users).doc(user.uid);

  @override
  Stream<DriverProfile?> watchProfile() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);
    return _document(user).snapshots().map(
      (snapshot) => DriverProfileDto.fromMap(
        snapshot.data(),
        authName: user.displayName ?? '',
        phone: user.phoneNumber ?? '',
      ),
    );
  }

  @override
  Future<void> setNewOrders({required bool isOn}) => _document(
    _auth.currentUser!,
  ).set(DriverProfileDto.newOrdersToMap(isOn: isOn), SetOptions(merge: true));

  @override
  Future<String?> takePhoto({required bool fromGallery}) =>
      _camera.takeProfilePhoto(fromGallery: fromGallery);

  @override
  Future<void> setPhoto(String filePath) async {
    final path = StoragePaths.profilePhoto(
      _auth.currentUser!.uid,
      name: newRequestId(),
    );
    await _uploader.upload(filePath: filePath, storagePath: path);
    await _replacePhoto(path);
  }

  @override
  Future<void> removePhoto() => _replacePhoto(null);

  /// In a transaction, because a normal write made offline is sent later, after
  /// the driver was told that it failed.
  Future<void> _replacePhoto(String? path) async {
    final document = _document(_auth.currentUser!);
    final old = await _firestore
        .runTransaction((transaction) async {
          final data = (await transaction.get(document)).data();
          transaction.set(document, {
            FirestoreFields.photo: path ?? FieldValue.delete(),
          }, SetOptions(merge: true));
          return data?[FirestoreFields.photo];
        })
        .timeout(serverTimeout);
    // Nobody waits for it. A file that stays behind is not shown anywhere.
    if (old is String && old.isNotEmpty) unawaited(_delete(old));
  }

  Future<void> _delete(String path) async {
    try {
      await _uploader.delete(path);
    } catch (error) {
      log('Could not delete the old photo', error: error);
    }
  }
}
