import 'dart:async';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/fleet_session.dart';
import 'package:injectable/injectable.dart';

enum AccountAccess {
  signedOut,

  /// Signed in, but the profile is not completed.
  newUser,

  /// Signed in, but the role has not been read yet.
  unknown,
  notDriver,

  /// An independent driver.
  driver,

  /// One of Gebha's own drivers, signed in with the code of one shift.
  fleetDriver,
}

/// Who is signed in and what they may open.
abstract interface class Session {
  /// As it was the last time it was read.
  AccountAccess get access;

  /// The shift of a [AccountAccess.fleetDriver]. Null for everyone else.
  FleetSession? get fleet;

  /// Why the last session ended, for the login screen. Null when the user
  /// signed out.
  String? get endMessage;

  /// Fires whenever a signed-in user is signed out, by them or by the server.
  Stream<void> get ended;

  /// Reads the role from the server. Signs out if the account was disabled or
  /// deleted, or had its sessions revoked.
  Future<ResultApi<AccountAccess>> refresh();

  Future<ResultApi<void>> signOut();

  /// Ends the session of a [AccountAccess.fleetDriver], who cannot sign out.
  /// The login screen says [message]. Does nothing for everyone else.
  Future<void> end(String message);
}

@LazySingleton(as: Session)
class FirebaseSession implements Session {
  FirebaseSession(this._auth, this._fleetStore);

  final FirebaseAuth _auth;
  final FleetSessionStore _fleetStore;

  /// Kept with its user, so that nobody gets the role of the account before.
  ({String uid, bool isDriver, FleetSession? fleet})? _role;
  bool _isSigningOut = false;

  @override
  String? endMessage;

  @override
  AccountAccess get access {
    final user = _auth.currentUser;
    if (user == null) return AccountAccess.signedOut;
    // Before the name, which such an account does not have.
    if (fleet != null) return AccountAccess.fleetDriver;
    // The name is saved last when a profile is completed.
    if (user.displayName?.isEmpty ?? true) return AccountAccess.newUser;
    return switch (_role) {
      (:final uid, :final isDriver, fleet: _) when uid == user.uid =>
        isDriver ? AccountAccess.driver : AccountAccess.notDriver,
      _ => AccountAccess.unknown,
    };
  }

  @override
  FleetSession? get fleet => switch (_role) {
    (:final uid, isDriver: _, :final fleet)
        when uid == _auth.currentUser?.uid =>
      fleet,
    _ => null,
  };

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
        await _recallFleet(user);
      }
      if (!isOffline || !_worksOffline) {
        return AppError(messageError, type: type);
      }
    }
    return Success(access);
  }

  bool get _worksOffline => switch (access) {
    AccountAccess.driver || AccountAccess.fleetDriver => true,
    AccountAccess.signedOut ||
    AccountAccess.newUser ||
    AccountAccess.unknown ||
    AccountAccess.notDriver => false,
  };

  /// The saved token may have ended, and only the server gives a new one. An
  /// independent driver is asked to try again then, as always.
  Future<void> _recallFleet(User user) async {
    if (_role?.uid == user.uid) return;
    final saved = await guardApi(
      'savedFleetSession',
      () => _fleetStore.read(user.uid),
    );
    if (saved case Success(data: final fleet?)) {
      _role = (uid: user.uid, isDriver: false, fleet: fleet);
      endMessage = null;
    }
  }

  String get _expiredMessage =>
      _role?.fleet == null ? texts.sessionExpired : texts.fleetSessionEnded;

  Future<void> _readRole(User user, {required bool fromServer}) async {
    try {
      // The profile may have been completed in the customer app meanwhile.
      if (fromServer && access == AccountAccess.newUser) await user.reload();
      final token = await user.getIdTokenResult(fromServer);
      final fleet = FleetSession.fromClaims(token.claims);
      _role = (
        uid: user.uid,
        isDriver: token.claims?['role'] == 'driver',
        fleet: fleet,
      );
      endMessage = null;
      if (fleet != null) await _fleetStore.save(user.uid, fleet);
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
          ? texts.accountDisabled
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
      fallback: texts.errorSignOut,
    );
    if (result is AppError) _isSigningOut = false;
    return result;
  }

  @override
  Future<void> end(String message) async {
    // A message is there only when it is ending already.
    if (access != AccountAccess.fleetDriver || endMessage != null) return;
    endMessage = message;
    final result = await guardApi('endSession', _auth.signOut);
    if (result is AppError) {
      endMessage = null;
    } else {
      await guardApi('forgetFleetSession', _fleetStore.clear);
    }
  }
}
