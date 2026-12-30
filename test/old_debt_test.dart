import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/auth/data/repo/auth_data_source_imp.dart';
import 'package:gebha_driver/features/auth/data/repo/auth_repo_imp.dart';

const String _phone = '+201001234567';

/// Signed in with the phone, before the profile is completed.
class _User extends Fake implements User {
  _User(this.displayName);

  @override
  final String? displayName;
  @override
  String get phoneNumber => _phone;
}

class _Credential extends Fake implements UserCredential {
  _Credential(this.user);

  @override
  final User user;
}

class _Auth extends Fake implements FirebaseAuth {
  _Auth(this.currentUser);

  @override
  final User currentUser;

  @override
  Future<UserCredential> signInWithCredential(
    AuthCredential credential,
  ) async => _Credential(currentUser);
}

// ignore: subtype_of_sealed_class
class _Snapshot extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this.exists);

  @override
  final bool exists;
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _Document(this.read);

  final bool Function() read;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => _Snapshot(read());
}

// ignore: subtype_of_sealed_class
class _Collection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.onDoc);

  final _Document Function(String? id) onDoc;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) => onDoc(path);
}

class _Firestore extends Fake implements FirebaseFirestore {
  _Firestore(this.hasDebt);

  final bool Function() hasDebt;
  final List<String> read = [];

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _Collection((id) {
        read.add('$name/$id');
        return _Document(hasDebt);
      });
}

void main() {
  (AuthRepoImpl, _Firestore) repo(
    bool Function() hasDebt, {
    String? displayName,
  }) {
    final firestore = _Firestore(hasDebt);
    return (
      AuthRepoImpl(
        FirebaseAuthDataSource(_Auth(_User(displayName)), firestore),
      ),
      firestore,
    );
  }

  Future<ResultApi<Object?>> signIn(AuthRepoImpl repo) =>
      repo.verifyCode(verificationId: 'id', smsCode: '123456');

  test('a number with an old debt is sent to support', () async {
    final (auth, firestore) = repo(() => true);
    final code = await signIn(auth);
    expect((code as AppError).messageError, contains('تواصل مع الدعم'));
    // An interrupted sign-up does not sign in again.
    final profile = await auth.completeProfile(
      name: 'محمد',
      password: '123456',
    );
    expect((profile as AppError).messageError, contains('تواصل مع الدعم'));
    expect(firestore.read.toSet(), {'closedDebts/00201001234567'});
  });

  test('a new number without a debt goes on', () async {
    expect(await signIn(repo(() => false).$1), isA<Success<Object?>>());
  });

  test('a rule that is not published yet stops nobody', () async {
    final (auth, _) = repo(
      () => throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      ),
    );
    expect(await signIn(auth), isA<Success<Object?>>());
  });

  test('an existing account is not asked about a debt', () async {
    final (auth, firestore) = repo(() => true, displayName: 'محمد');
    expect(await signIn(auth), isA<Success<Object?>>());
    expect(firestore.read, isEmpty);
  });
}
