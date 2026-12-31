import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:injectable/injectable.dart';

/// What replaces the parts of Firebase that need the Blaze plan during the
/// trial. Everything is null in normal use.
class TrialSettings {
  const TrialSettings({this.functionsUrl, this.cloudinary});

  factory TrialSettings.fromJson(Map<String, dynamic> json) {
    final url = Uri.tryParse('${json[FirestoreFields.functionsUrl] ?? ''}');
    return TrialSettings(
      // The user's token goes there, so never without encryption.
      functionsUrl: url != null && url.isScheme('https') ? url : null,
      cloudinary: switch (json) {
        {
          FirestoreFields.cloudinaryCloud: final String cloud,
          FirestoreFields.cloudinaryPreset: final String preset,
        }
            when cloud.isNotEmpty && preset.isNotEmpty =>
          (cloud: cloud, preset: preset),
        _ => null,
      },
    );
  }

  /// The address of the trial server, which runs the Cloud Functions.
  final Uri? functionsUrl;

  /// Where the photos go instead of Firebase Storage.
  final ({String cloud, String preset})? cloudinary;
}

/// Reads `appConfig/trial`. Deleting that document takes every app back to
/// Cloud Functions and Storage, without a new build.
@lazySingleton
class TrialConfig {
  TrialConfig(this._firestore, this._client);

  final FirebaseFirestore _firestore;
  final http.Client _client;
  TrialSettings? _settings;

  /// Read once each time the app runs. Only signed-in users may read it, so a
  /// failure is not kept, and neither is an old copy on the phone that says the
  /// document does not exist.
  ///
  /// Throws `unavailable` when neither the server nor the phone has them: empty
  /// settings would send everything to parts of Firebase that are not there.
  Future<TrialSettings> settings() async {
    if (_settings case final known?) return known;
    final document = _firestore.doc(FirestorePaths.trialSettings);
    try {
      final saved = await document.get().timeout(const Duration(seconds: 10));
      final settings = TrialSettings.fromJson(saved.data() ?? const {});
      if (saved.exists || !saved.metadata.isFromCache) _settings = settings;
      return settings;
    } catch (error) {
      log('The trial settings were not read', error: error);
      // Nobody is signed in.
      if (error case FirebaseException(code: 'permission-denied')) {
        return const TrialSettings();
      }
    }
    return _settings = await _onPhone(document);
  }

  Future<TrialSettings> _onPhone(
    DocumentReference<Map<String, dynamic>> document,
  ) async {
    try {
      final saved = await document.get(const GetOptions(source: Source.cache));
      if (saved.data() case final data?) return TrialSettings.fromJson(data);
    } on FirebaseException catch (error) {
      log('The phone has no trial settings', error: error);
    }
    throw FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
      message: 'The trial settings could not be read',
    );
  }

  /// The free host sleeps when nobody uses it and needs about a minute to wake,
  /// so the apps call it when they open and after signing in.
  Future<void> wake() async {
    try {
      final url = (await settings()).functionsUrl;
      if (url == null) return;
      await _client.get(url);
    } catch (error) {
      log('The trial server did not wake', error: error);
    }
  }
}
