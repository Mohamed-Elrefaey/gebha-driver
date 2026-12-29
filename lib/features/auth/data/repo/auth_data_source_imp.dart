import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/core/utils/egyptian_phone.dart';

import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_data_source_interface.dart';

@LazySingleton(as: AuthDataSource)
class FirebaseAuthDataSource implements AuthDataSource {
  const FirebaseAuthDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  String? get phoneNumber => _auth.currentUser?.phoneNumber;

  /// Exists only for numbers with a password. Readable before sign-in, so it
  /// must not hold any personal data.
  DocumentReference<Map<String, dynamic>> _registration(String phoneNumber) =>
      _firestore
          .collection(FirestoreCollections.registeredPhones)
          .doc(EgyptianPhone.toDatabase(phoneNumber));

  /// Must stay the same as in the customer app, because an account works in both.
  ///
  /// Firebase has no phone and password sign-in, so the password belongs to an
  /// email made from the number. The user never sees it, and the domain is the
  /// project's own so nobody else can receive its mail.
  static String _emailFor(String phoneNumber) =>
      '${EgyptianPhone.toDatabase(phoneNumber)}@gebha-14.firebaseapp.com';

  @override
  Future<bool> isRegistered(String phoneNumber) async {
    final snapshot = await _registration(phoneNumber)
        .get(const GetOptions(source: Source.server))
        .timeout(serverTimeout);
    return snapshot.exists;
  }

  @override
  Future<SignedIn> signInWithPassword({
    required String phoneNumber,
    required String password,
  }) => _signIn(
    EmailAuthProvider.credential(
      email: _emailFor(phoneNumber),
      password: password,
    ),
  );

  /// Turns Firebase's callbacks into one future; the first callback wins.
  @override
  Future<PhoneVerification> sendCode(
    String phoneNumber, {
    int? resendToken,
  }) async {
    await _auth.setLanguageCode(texts.localeName);
    final completer = Completer<PhoneVerification>();

    void fail(Object error, [StackTrace? stackTrace]) {
      if (!completer.isCompleted) completer.completeError(error, stackTrace);
    }

    _auth
        .verifyPhoneNumber(
          phoneNumber: phoneNumber,
          forceResendingToken: resendToken,
          // Zero turns off SMS auto-read, so nobody is signed in behind the
          // verify screen. Instant verification can still happen.
          timeout: Duration.zero,
          verificationCompleted: (credential) async {
            if (completer.isCompleted) return;
            try {
              final signedIn = await _signIn(credential);
              if (!completer.isCompleted) completer.complete(signedIn);
            } catch (e, stackTrace) {
              fail(e, stackTrace);
            }
          },
          verificationFailed: fail,
          codeSent: (verificationId, resendToken) {
            if (completer.isCompleted) return;
            completer.complete(
              CodeSent(
                phoneNumber: phoneNumber,
                verificationId: verificationId,
                resendToken: resendToken,
              ),
            );
          },
          codeAutoRetrievalTimeout: (_) {},
        )
        .catchError(fail);

    return completer.future;
  }

  @override
  Future<SignedIn> verifyCode({
    required String verificationId,
    required String smsCode,
  }) => _signIn(
    PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    ),
  );

  @override
  Future<void> completeProfile({
    required String name,
    required String password,
  }) async {
    final user = _auth.currentUser!;
    final phoneNumber = user.phoneNumber!;

    await _setPassword(user, password);

    final batch = _firestore.batch()
      ..set(_firestore.collection(FirestoreCollections.users).doc(user.uid), {
        FirestoreFields.name: name,
        FirestoreFields.phone: EgyptianPhone.toDatabase(phoneNumber),
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
        FirestoreFields.termsAcceptedAt: FieldValue.serverTimestamp(),
      })
      ..set(_registration(phoneNumber), {
        FirestoreFields.registeredAt: FieldValue.serverTimestamp(),
      });
    // Offline, Firestore waits for the server forever instead of failing.
    await batch.commit().timeout(serverTimeout);

    // Last, because a user without a name is still treated as new.
    await user.updateDisplayName(name);
  }

  @override
  Future<void> resetPassword(String password) =>
      _setPassword(_auth.currentUser!, password);

  Future<void> _setPassword(User user, String password) async {
    // Already linked on a reset, or when an earlier sign-up attempt failed
    // after this step.
    final hasPassword = user.providerData.any(
      (info) => info.providerId == EmailAuthProvider.PROVIDER_ID,
    );
    if (hasPassword) {
      await user.updatePassword(password);
    } else {
      await user.linkWithCredential(
        EmailAuthProvider.credential(
          email: _emailFor(user.phoneNumber!),
          password: password,
        ),
      );
    }
  }

  Future<SignedIn> _signIn(AuthCredential credential) async {
    final result = await _auth.signInWithCredential(credential);
    // Not additionalUserInfo.isNewUser: that is false on the second sign-in,
    // even if the user left before completing their profile.
    return SignedIn(isNewUser: result.user?.displayName?.isEmpty ?? true);
  }
}
