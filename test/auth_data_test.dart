import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/auth/data/repo/auth_data_source_imp.dart';
import 'package:gebha_driver/features/auth/data/repo/auth_repo_imp.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';

class FakeFirestore extends Fake implements FirebaseFirestore {}

class FakeCredentialResult extends Fake implements UserCredential {
  @override
  User? get user => null;
}

class FakeAuth extends Fake implements FirebaseAuth {
  AuthCredential? credential;
  Object? error;

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    this.credential = credential;
    if (error case final error?) throw error;
    return FakeCredentialResult();
  }
}

void main() {
  late FakeAuth auth;
  late AuthRepoImpl repo;

  setUp(() {
    auth = FakeAuth();
    repo = AuthRepoImpl(FirebaseAuthDataSource(auth, FakeFirestore()));
  });

  Future<ResultApi<SignedIn>> signIn() =>
      repo.signInWithPassword(phoneNumber: '+201001234567', password: '123456');

  test('uses the same password account as the customer app', () async {
    expect(await signIn(), isA<Success<SignedIn>>());
    final credential = auth.credential! as EmailAuthCredential;
    expect(credential.email, '00201001234567@gebha-14.firebaseapp.com');
    expect(credential.password, '123456');
  });

  test('turns exceptions into Arabic messages', () async {
    for (final (error, message) in <(Object, String)>[
      (FirebaseAuthException(code: 'invalid-credential'), 'الباسورد'),
      (FirebaseAuthException(code: 'user-disabled'), 'موقوف'),
      (FirebaseAuthException(code: 'network-request-failed'), 'الإنترنت'),
      (StateError('x'), 'مقدرناش'),
    ]) {
      auth.error = error;
      final result = await signIn();
      expect((result as AppError).messageError, contains(message));
    }
  });
}
