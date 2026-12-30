import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gebha_driver/features/notifications/data/model/app_notification_dto.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_data_source_interface.dart';

/// Uses FCM tokens. The plugin now prefers installation ids (`register`), but
/// those must be enabled per platform and turn the token API off.
@LazySingleton(as: PushDataSource)
class FirebasePushDataSource implements PushDataSource {
  const FirebasePushDataSource(this._auth, this._firestore, this._messaging);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;

  /// Set while an old token still has to be deleted.
  static const String _staleTokenKey = 'stale_push_token';
  static const String _askedKey = 'push_permission_asked';

  DocumentReference<Map<String, dynamic>> _device(String token) => _firestore
      .collection(FirestoreCollections.users)
      .doc(_auth.currentUser!.uid)
      .collection(FirestoreCollections.devices)
      .doc(token);

  @override
  Future<String?> getToken() async {
    // On iOS, asking before Apple has sent its own token throws. The simulator
    // or an app without the push capability may never get one.
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        await _messaging.getAPNSToken() == null) {
      return null;
    }
    // The last user signed out offline. Without a new token this user would
    // get their messages.
    final storage = await SharedPreferences.getInstance();
    if (storage.getBool(_staleTokenKey) ?? false) await deleteToken();
    // ignore: deprecated_member_use
    return _messaging.getToken();
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenChanges => _messaging.onTokenRefresh;

  @override
  Future<void> saveDevice(String token) => _device(token).set({
    FirestoreFields.app: AppNotificationDto.app,
    // The language of its messages.
    FirestoreFields.language: texts.localeName,
    FirestoreFields.platform: defaultTargetPlatform.name.toLowerCase(),
    FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
  });

  @override
  Future<void> deleteDevice(String token) => _device(token).delete();

  @override
  Future<void> deleteToken() async {
    final storage = await SharedPreferences.getInstance();
    await storage.setBool(_staleTokenKey, true);
    // ignore: deprecated_member_use
    await _messaging.deleteToken();
    await storage.remove(_staleTokenKey);
  }

  @override
  Future<bool> isAllowed() async =>
      _isAllowed(await _messaging.getNotificationSettings());

  @override
  Future<bool> requestPermission() async =>
      _isAllowed(await _messaging.requestPermission());

  @override
  Future<bool> wasPermissionAsked() async =>
      (await SharedPreferences.getInstance()).getBool(_askedKey) ?? false;

  @override
  Future<void> markPermissionAsked() async =>
      (await SharedPreferences.getInstance()).setBool(_askedKey, true);

  static bool _isAllowed(NotificationSettings settings) =>
      switch (settings.authorizationStatus) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => true,
        _ => false,
      };

  @override
  Future<NotificationTarget?> takeLaunchTarget() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _target(message);
  }

  @override
  Stream<NotificationTarget> get openedTargets =>
      FirebaseMessaging.onMessageOpenedApp.map(_target);

  @override
  Stream<PushMessage> get receivedMessages => FirebaseMessaging.onMessage
      .map(AppNotificationDto.fromPush)
      .where((message) => message != null)
      .cast<PushMessage>();

  @override
  Future<void> playSoundWhileOpen() =>
      // With `alert: true` the message would show twice.
      _messaging.setForegroundNotificationPresentationOptions(sound: true);

  static NotificationTarget _target(RemoteMessage message) =>
      AppNotificationDto.targetFromMap(message.data);
}
