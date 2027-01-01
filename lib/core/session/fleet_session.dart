import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the token of one of Gebha's own drivers says: the shift they signed in
/// for, and the session of this phone in it. A replacement code starts another
/// session, and then this one is refused everywhere.
class FleetSession {
  const FleetSession({required this.shiftId, required this.sessionId});

  /// Null when the token is not of a driver of Gebha.
  static FleetSession? fromClaims(Map<String, dynamic>? claims) =>
      switch (claims) {
        {
          'role': 'fleetDriver',
          'shiftId': final String shiftId,
          'sessionId': final String sessionId,
        } =>
          FleetSession(shiftId: shiftId, sessionId: sessionId),
        _ => null,
      };

  final String shiftId;
  final String sessionId;
}

/// Remembers the session on the phone. A token ends after an hour and cannot be
/// renewed offline, but a driver who opens the app then must still be in. It
/// opens nothing on the server, which reads only the token.
@lazySingleton
class FleetSessionStore {
  const FleetSessionStore();

  static const String _key = 'fleet_session';

  Future<void> save(String userId, FleetSession session) async {
    final storage = await SharedPreferences.getInstance();
    await storage.setStringList(_key, [
      userId,
      session.shiftId,
      session.sessionId,
    ]);
  }

  Future<FleetSession?> read(String userId) async {
    final storage = await SharedPreferences.getInstance();
    return switch (storage.getStringList(_key)) {
      [final saved, final shiftId, final sessionId] when saved == userId =>
        FleetSession(shiftId: shiftId, sessionId: sessionId),
      _ => null,
    };
  }

  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}
