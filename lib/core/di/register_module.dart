import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/photos/cloudinary_photos.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/features/orders/data/repo/order_photos_data_source_imp.dart';
import 'package:gebha_driver/features/orders/domain/repo/order_photos_data_source_interface.dart';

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

  @lazySingleton
  CloudinaryPhotos get cloudinary => CloudinaryPhotos(http.Client());

  /// Where the photos are kept is chosen here and nowhere else.
  @lazySingleton
  PhotoUploader photoUploader(
    FirebaseStorage storage,
    CloudinaryPhotos cloudinary,
  ) => CloudinaryPhotos.isOn ? cloudinary : FirebasePhotoUploader(storage);

  @lazySingleton
  OrderPhotosDataSource orderPhotos(
    FirebaseStorage storage,
    CloudinaryPhotos cloudinary,
  ) => CloudinaryPhotos.isOn
      ? CloudinaryOrderPhotosDataSource(cloudinary)
      : FirebaseOrderPhotosDataSource(storage);
}
