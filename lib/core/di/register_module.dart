import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  FirebaseAuth get auth => FirebaseAuth.instance;

  @lazySingleton
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// The region must be the one the functions are deployed to.
  @lazySingleton
  FirebaseFunctions get functions =>
      FirebaseFunctions.instanceFor(region: 'europe-west1');

  @lazySingleton
  FirebaseMessaging get messaging => FirebaseMessaging.instance;

  /// Gives up on a lost connection after a while, so the user can try again.
  @lazySingleton
  FirebaseStorage get storage =>
      FirebaseStorage.instance
        ..setMaxUploadRetryTime(const Duration(seconds: 30));

  @lazySingleton
  ImagePicker get imagePicker => ImagePicker();
}
