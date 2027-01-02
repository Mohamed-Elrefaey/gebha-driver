import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:intl/intl.dart';

/// [piasters] in pounds, such as `205 ج.م` or `20.50 ج.م`.
String formatPrice(int piasters) =>
    texts.priceInPounds(ltr(typedPrice(piasters)));

/// Such as `النهاردة 12:41`, `امبارح 9:12` or `28/12/2026 6:30`.
String formatOrderTime(DateTime time, {DateTime? now}) =>
    texts.dayAndTime(formatDay(time, now: now), formatTime(time));

/// Such as `النهاردة`, `امبارح` or `28/12/2026`.
String formatDay(DateTime time, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(time.year, time.month, time.day)).inDays;
  return switch (days) {
    -1 => texts.tomorrow,
    0 => texts.today,
    1 => texts.yesterday,
    _ => '\u2066${time.day}/${time.month}/${time.year}\u2069',
  };
}

/// Such as `12:41 م`.
String formatTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final digits = ltr('$hour:$minute');
  return time.hour < 12 ? texts.timeMorning(digits) : texts.timeEvening(digits);
}

/// The amount typed in pounds, such as `20.5`, in piasters. Null when it is
/// not an amount. Works on the digits, so nothing is lost to rounding.
int? parsePrice(String pounds) {
  final match = RegExp(r'^(\d+)(?:\.(\d{0,2}))?$').firstMatch(pounds.trim());
  if (match == null) return null;
  return int.parse(match[1]!) * 100 +
      int.parse((match[2] ?? '').padRight(2, '0'));
}

/// [piasters] as the customer types it, the opposite of [parsePrice].
String typedPrice(int piasters) {
  // The sign is written once: dividing a negative amount would lose it below
  // one pound, and repeat it on the piasters.
  final sign = piasters < 0 ? '-' : '';
  final pounds = '$sign${piasters.abs() ~/ 100}';
  final rest = piasters.abs() % 100;
  return rest == 0 ? pounds : '$pounds.${rest.toString().padLeft(2, '0')}';
}

/// Keeps a code, number or price in its own order inside Arabic text.
String ltr(String text) => '\u2066$text\u2069';

/// Such as `44,700 كم`.
String formatOdometer(int km) => texts.distanceInKilometers(
  ltr(NumberFormat.decimalPattern('en').format(km)),
);

/// Such as `450 متر` or `3.2 كم`.
String formatDistance(num meters) => meters < 950
    ? texts.distanceInMeters(ltr('${(meters / 50).round() * 50}'))
    : texts.distanceInKilometers(ltr((meters / 1000).toStringAsFixed(1)));
