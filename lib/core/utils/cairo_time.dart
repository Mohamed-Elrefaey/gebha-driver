/// The days of the server, which are Cairo's wherever the phone is. A day is the
/// midnight of its date in UTC, so that days can be counted.
library;

/// The day in Cairo at the moment [at].
DateTime cairoDay(DateTime at) {
  final utc = at.toUtc();
  final local = utc.add(Duration(hours: _isSummer(utc) ? 3 : 2));
  return DateTime.utc(local.year, local.month, local.day);
}

/// Such as `2026-12-31T09`, the hour in Cairo at the moment [at].
String cairoHour(DateTime at) {
  final utc = at.toUtc();
  final local = utc.add(Duration(hours: _isSummer(utc) ? 3 : 2));
  return local.toIso8601String().substring(0, 13);
}

/// The first moment of [day] in Cairo.
DateTime startOfCairoDay(DateTime day) {
  // There is no midnight on the day summer time starts: it starts at 01:00.
  final inSummer = day.subtract(const Duration(hours: 3));
  return cairoDay(inSummer) == day
      ? inSummer
      : day.subtract(const Duration(hours: 2));
}

/// Such as `2026-12-31`, as the server reads a day.
String serverDay(DateTime day) => day.toIso8601String().substring(0, 10);

/// Egypt's summer time goes from the last Friday of April to the end of the last
/// Thursday of October.
bool _isSummer(DateTime utc) {
  final start = _lastOf(utc.year, DateTime.april, DateTime.friday);
  final end = _lastOf(utc.year, DateTime.october, DateTime.thursday);
  // The clock moves at midnight, which is 22:00 in UTC in winter and 21:00 in
  // summer.
  return !utc.isBefore(start.subtract(const Duration(hours: 2))) &&
      utc.isBefore(end.add(const Duration(hours: 21)));
}

DateTime _lastOf(int year, int month, int weekday) {
  final last = DateTime.utc(year, month + 1, 0);
  return last.subtract(Duration(days: (last.weekday - weekday) % 7));
}
