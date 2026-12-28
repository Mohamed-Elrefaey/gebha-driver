/// The server's time, so a wrong clock on the phone cannot change a deadline.
class ServerClock {
  const ServerClock(this._syncedAt, this._elapsed);

  final DateTime _syncedAt;

  /// How long ago the server was asked.
  final Duration Function() _elapsed;

  DateTime now() => _syncedAt.add(_elapsed());
}
