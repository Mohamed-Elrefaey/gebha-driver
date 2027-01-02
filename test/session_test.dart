import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/fleet_session.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeToken extends Fake implements IdTokenResult {
  FakeToken(this.claims);

  @override
  final Map<String, dynamic>? claims;
}

class FakeUser extends Fake implements User {
  FakeUser({this.uid = 'u1', this.displayName = 'محمد'});

  @override
  final String uid;

  @override
  String? displayName;

  /// Of the token of a driver of Gebha.
  ({String shiftId, String sessionId})? fleet;

  /// The saved token ended, and a new one needs the server.
  bool isTokenOver = false;

  String? savedRole;
  String? serverRole;

  /// Thrown by reads from the server.
  String? errorCode;

  /// The name after a reload.
  String? serverName;

  @override
  Future<void> reload() async => displayName = serverName ?? displayName;

  @override
  Future<IdTokenResult> getIdTokenResult([bool forceRefresh = false]) async {
    if (forceRefresh) {
      if (errorCode case final code?) throw FirebaseAuthException(code: code);
      savedRole = serverRole;
    } else if (isTokenOver) {
      throw FirebaseAuthException(code: 'network-request-failed');
    }
    return FakeToken({
      'role': ?savedRole,
      'shiftId': ?fleet?.shiftId,
      'sessionId': ?fleet?.sessionId,
    });
  }
}

class FakeAuth extends Fake implements FirebaseAuth {
  FakeAuth(this.currentUser);

  @override
  User? currentUser;

  final StreamController<User?> changes = StreamController();

  void emit(User? user) => changes.add(currentUser = user);

  @override
  Stream<User?> authStateChanges() => changes.stream;

  @override
  Future<void> signOut() async => emit(null);
}

void main() {
  late FakeUser user;
  late FakeAuth auth;
  late FirebaseSession session;

  setUp(() {
    user = FakeUser();
    auth = FakeAuth(user);
    SharedPreferences.setMockInitialValues({});
    session = FirebaseSession(auth, const FleetSessionStore());
  });

  Future<AccountAccess?> refresh() async => switch (await session.refresh()) {
    Success(:final data) => data,
    AppError() => null,
  };

  test('only the role driver is a driver', () async {
    expect(session.access, AccountAccess.unknown);
    for (final role in [null, 'customer', 'admin']) {
      user.serverRole = role;
      expect(await refresh(), AccountAccess.notDriver, reason: '$role');
    }
    user.serverRole = 'driver';
    expect(await refresh(), AccountAccess.driver);
    expect(session.access, AccountAccess.driver);

    // The next account does not get the role of this one.
    auth.currentUser = FakeUser(uid: 'u2');
    expect(session.access, AccountAccess.unknown);
    auth.currentUser = null;
    expect(await refresh(), AccountAccess.signedOut);
  });

  test('a profile completed in the customer app is noticed', () async {
    user.displayName = null;
    expect(await refresh(), AccountAccess.newUser);
    user.serverName = 'محمد';
    expect(await refresh(), AccountAccess.notDriver);
  });

  test('offline, only a driver goes on with the saved role', () async {
    user.errorCode = 'network-request-failed';
    expect(await refresh(), isNull);
    expect(auth.currentUser, isNotNull);

    user.savedRole = 'driver';
    expect(await refresh(), AccountAccess.driver);
  });

  test('a disabled account or an ended session is signed out', () async {
    final ended = <String?>[];
    final subscription = session.ended.listen(
      (_) => ended.add(session.endMessage),
    );
    for (final (code, message) in [
      ('user-disabled', 'موقوف'),
      ('user-token-expired', 'انتهت'),
      ('user-not-found', 'انتهت'),
    ]) {
      auth.emit(user);
      await pumpEventQueue();
      user.errorCode = code;
      expect(await refresh(), AccountAccess.signedOut);
      await pumpEventQueue();
      expect(ended.last, contains(message), reason: code);
    }
    expect(ended, hasLength(3));

    // Signing in clears the message.
    user.errorCode = null;
    auth.emit(user);
    await refresh();
    expect(session.endMessage, isNull);
    unawaited(subscription.cancel());
  });

  test(
    'says why when Firebase signs out by itself, not when the user does',
    () async {
      final ended = <String?>[];
      final subscription = session.ended.listen(
        (_) => ended.add(session.endMessage),
      );
      auth.emit(user);
      await pumpEventQueue();
      await session.signOut();
      await pumpEventQueue();
      auth.emit(user);
      await pumpEventQueue();
      auth.emit(null);
      await pumpEventQueue();
      expect(ended, [null, contains('انتهت')]);
      unawaited(subscription.cancel());
    },
  );

  group('a driver of Gebha', () {
    setUp(() {
      user
        ..displayName = null
        ..serverRole = 'fleetDriver'
        ..fleet = (shiftId: 's1', sessionId: 'n1');
    });

    test('has a role of their own, and needs no name', () async {
      expect(await refresh(), AccountAccess.fleetDriver);
      expect(session.access, AccountAccess.fleetDriver);
      expect(session.fleet?.shiftId, 's1');
      expect(session.fleet?.sessionId, 'n1');

      auth.currentUser = FakeUser(uid: 'u2');
      expect(session.access, AccountAccess.unknown);
      expect(session.fleet, isNull);
    });

    test('is not a driver without a shift in the token', () async {
      user
        ..displayName = 'محمد'
        ..fleet = null;
      expect(await refresh(), AccountAccess.notDriver);
    });

    test('opens the app offline, even after the token ended', () async {
      await refresh();
      user
        ..errorCode = 'network-request-failed'
        ..isTokenOver = true;
      expect(await refresh(), AccountAccess.fleetDriver);

      // The app was closed and opened.
      session = FirebaseSession(auth, const FleetSessionStore());
      expect(await refresh(), AccountAccess.fleetDriver);
      expect(session.fleet?.shiftId, 's1');
      expect(auth.currentUser, isNotNull);

      // Nobody else gets in with it.
      auth.currentUser = FakeUser(uid: 'u2')
        ..errorCode = 'network-request-failed'
        ..isTokenOver = true;
      expect(await refresh(), isNull);
    });

    test(
      'is signed out when the session ends, with the first reason',
      () async {
        final ended = <String?>[];
        final subscription = session.ended.listen(
          (_) => ended.add(session.endMessage),
        );
        auth.emit(user);
        await pumpEventQueue();
        await refresh();
        await Future.wait([session.end('اتقفلت'), session.end('تانية')]);
        await pumpEventQueue();
        expect(ended, ['اتقفلت']);
        expect(session.access, AccountAccess.signedOut);
        expect(await const FleetSessionStore().read(user.uid), isNull);

        // A server that ends the session says it in words of the shift.
        auth.emit(user);
        await refresh();
        user.errorCode = 'user-token-expired';
        await refresh();
        await pumpEventQueue();
        expect(ended.last, contains('الإدارة'));
        unawaited(subscription.cancel());
      },
    );
  });

  test('only a driver of Gebha can be ended by the app', () async {
    user.serverRole = 'driver';
    await refresh();
    await session.end('اتقفلت');
    expect(session.access, AccountAccess.driver);
    expect(session.endMessage, isNull);
  });
}
