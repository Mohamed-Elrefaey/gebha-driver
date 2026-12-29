import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/core/photos/trial_photos.dart';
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

  /// iOS shows and plays a message while the app is open only when it is told to.
  @lazySingleton
  FirebaseMessaging get messaging {
    final messaging = FirebaseMessaging.instance;
    unawaited(
      messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      ),
    );
    return messaging;
  }

  /// Gives up on a lost connection after a while, so the user can try again.
  @lazySingleton
  FirebaseStorage get storage =>
      FirebaseStorage.instance
        ..setMaxUploadRetryTime(const Duration(seconds: 30));

  @lazySingleton
  ImagePicker get imagePicker => ImagePicker();

  @lazySingleton
  http.Client get httpClient => http.Client();

  @lazySingleton
  TrialPhotos trialPhotos(TrialConfig trial, http.Client client) =>
      TrialPhotos(trial, client, () => storage);

  @lazySingleton
  PhotoUploader photoUploader(TrialPhotos photos) => photos;

  @lazySingleton
  OrderPhotosDataSource orderPhotos(TrialPhotos photos) => photos;
}
