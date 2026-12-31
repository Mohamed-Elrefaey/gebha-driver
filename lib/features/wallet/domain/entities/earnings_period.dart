import 'package:gebha_driver/core/utils/cairo_time.dart';

enum EarningsPeriod {
  today,
  week,
  month,

  /// The longest period the server adds up: 366 days.
  year;

  /// The first and last day of the period that holds [now], in Cairo. The week
  /// starts on Saturday, as in Egypt.
  ({DateTime from, DateTime to}) days(DateTime now) {
    final to = cairoDay(now);
    final from = switch (this) {
      today => to,
      week => to.subtract(Duration(days: (to.weekday - DateTime.saturday) % 7)),
      month => DateTime.utc(to.year, to.month),
      year => to.subtract(const Duration(days: 365)),
    };
    return (from: from, to: to);
  }
}
