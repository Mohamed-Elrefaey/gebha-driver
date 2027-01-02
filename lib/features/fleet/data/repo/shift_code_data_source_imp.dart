import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_data_source_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: ShiftCodeDataSource)
class FirebaseShiftCodeDataSource implements ShiftCodeDataSource {
  const FirebaseShiftCodeDataSource(this._auth, this._firestore, this._client);

  static const String _deviceKey = 'fleet_device_id';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _client;

  DocumentReference<Map<String, dynamic>> get _settings =>
      _firestore.doc(FirestorePaths.fleetConfig);

  @override
  Stream<bool> watchEnabled() => _settings.snapshots().map(
    (snapshot) => snapshot.data()?[FirestoreFields.enabled] == true,
  );

  @override
  Future<String> redeem(String code, {required String requestId}) async {
    final settings = await _settings.get().timeout(const Duration(seconds: 10));
    final answer = await _client.call(
      'redeemShiftCode',
      {
        'code': code,
        'deviceId': await _deviceId(),
        FirestoreFields.requestId: requestId,
      },
      requestId: requestId,
      // Only https. Without it the call goes to Cloud Functions.
      server: TrialSettings.fromJson(settings.data() ?? const {}).functionsUrl,
    );
    return answer['token'] as String;
  }

  /// Made by the app, and says nothing about the phone.
  Future<String> _deviceId() async {
    final storage = await SharedPreferences.getInstance();
    if (storage.getString(_deviceKey) case final saved?) return saved;
    final id = newRequestId();
    await storage.setString(_deviceKey, id);
    return id;
  }

  @override
  Future<void> signIn(String token) => _auth.signInWithCustomToken(token);
}
