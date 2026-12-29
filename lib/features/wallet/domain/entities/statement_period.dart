enum StatementPeriod {
  today,
  week,
  month,
  all;

  /// The first moment of the period that holds [now]. Null for [all]. The week
  /// starts on Saturday, as in Egypt.
  DateTime? startAt(DateTime now) => switch (this) {
    today => DateTime(now.year, now.month, now.day),
    week => DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - DateTime.saturday) % 7,
    ),
    month => DateTime(now.year, now.month),
    all => null,
  };
}
