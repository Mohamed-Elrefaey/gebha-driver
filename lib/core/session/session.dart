import 'dart:async';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:injectable/injectable.dart';

enum AccountAccess {
  signedOut,

  /// Signed in, but the profile is not completed.
  newUser,

  /// Signed in, but the role has not been read yet.
  unknown,
  notDriver,
  driver,
}

/// Who is signed in and what they may open.
abstract interface class Session {
  /// As it was the last time it was read.
  AccountAccess get access;

  /// Why the last session ended, for the login screen. Null when the user
  /// signed out.
  String? get endMessage;

  /// Fires whenever a signed-in user is signed out, by them or by the server.
  Stream<void> get ended;

  /// Reads the role from the server. Signs out if the account was disabled or
  /// deleted, or had its sessions revoked.
  Future<ResultApi<AccountAccess>> refresh();

  Future<ResultApi<void>> signOut();
}

@LazySingleton(as: Session)
class FirebaseSession implements Session {
  FirebaseSession(this._auth);

  static const String _expiredMessage = 'جلستك انتهت، سجّل دخولك تاني';
  static const String _disabledMessage = 'الحساب ده موقوف';

  final FirebaseAuth _auth;

  /// Kept with its user, so that nobody gets the role of the account before.
  ({String uid, bool isDriver})? _role;
  bool _isSigningOut = false;

  @override
  String? endMessage;

  @override
  AccountAccess get access {
    final user = _auth.currentUser;
    if (user == null) return AccountAccess.signedOut;
    // The name is saved last when a profile is completed.
    if (user.displayName?.isEmpty ?? true) return AccountAccess.newUser;
    return switch (_role) {
      (:final uid, :final isDriver) when uid == user.uid =>
        isDriver ? AccountAccess.driver : AccountAccess.notDriver,
      _ => AccountAccess.unknown,
    };
  }

  @override
  Stream<void> get ended async* {
    var wasSignedIn = false;
    await for (final user in _auth.authStateChanges()) {
      if (user == null && wasSignedIn) {
        // On iOS Firebase can sign out by itself, before [refresh] fails.
        if (!_isSigningOut) endMessage ??= _expiredMessage;
        _isSigningOut = false;
        yield null;
      }
      wasSignedIn = user != null;
    }
  }

  @override
  Future<ResultApi<AccountAccess>> refresh() async {
    final user = _auth.currentUser;
    if (user == null) return Success(access);

    final result = await guardApi(
      'refreshAccess',
      () => _readRole(user, fromServer: true),
      timeout: serverTimeout,
    );
    if (result case AppError(:final messageError, :final type)) {
      final isOffline =
          type == AppErrorType.noInternet || type == AppErrorType.timeout;
      // A driver keeps working offline for as long as the saved token lasts.
      if (isOffline) {
        await guardApi(
          'savedAccess',
          () => _readRole(user, fromServer: false),
          timeout: serverTimeout,
        );
      }
      if (!isOffline || access != AccountAccess.driver) {
        return AppError(messageError, type: type);
      }
    }
    return Success(access);
  }

  Future<void> _readRole(User user, {required bool fromServer}) async {
    try {
      // The profile may have been completed in the customer app meanwhile.
      if (fromServer && access == AccountAccess.newUser) await user.reload();
      final token = await user.getIdTokenResult(fromServer);
      _role = (uid: user.uid, isDriver: token.claims?['role'] == 'driver');
      endMessage = null;
    } on FirebaseAuthException catch (error) {
      const endedCodes = {
        'user-disabled',
        'user-not-found',
        'user-token-expired',
        'invalid-user-token',
      };
      // Anything else, such as no internet, says nothing about the account.
      if (!endedCodes.contains(error.code)) rethrow;
      log('session ended: ${error.code}');
      endMessage = error.code == 'user-disabled'
          ? _disabledMessage
          : _expiredMessage;
      await _auth.signOut();
    }
  }

  @override
  Future<ResultApi<void>> signOut() async {
    _isSigningOut = true;
    endMessage = null;
    final result = await guardApi(
      'signOut',
      _auth.signOut,
      fallback: 'مقدرناش نسجّل خروجك، جرّب تاني',
    );
    if (result is AppError) _isSigningOut = false;
    return result;
  }
}
