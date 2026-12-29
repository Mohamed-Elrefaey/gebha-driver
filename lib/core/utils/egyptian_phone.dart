import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';

abstract final class EgyptianPhone {
  static const int length = 11;
  static String get invalidMessage => texts.phoneInvalid;

  static final RegExp _separators = RegExp(r'[\s\-()\u200e\u200f]');
  static final RegExp _mobile = RegExp(r'^(?:\+20|0020|20|0)(1[0125]\d{8})$');

  static final RegExp _prefix = RegExp(r'^(?:\+20|0020|20|0)1[0125]');

  /// Returns the number as `+201XXXXXXXXX`, or null if it is not a valid
  /// Egyptian mobile. Accepts Arabic digits, spaces and the country code.
  static String? toE164(String input) {
    final match = _mobile.firstMatch(_clean(input));
    return match == null ? null : '+20${match.group(1)}';
  }

  /// The format for saving to the database: `002` then the local number, such
  /// as `00201001234567`. Firebase Auth itself only accepts [toE164].
  static String? toDatabase(String input) =>
      toE164(input)?.replaceFirst('+', '00');

  /// Local digits in groups, such as `0100 123 4567`, kept left to right
  /// inside Arabic text. Input that is not a valid number is returned as is.
  static String toDisplay(String input) {
    final local = toE164(input)?.substring(2);
    if (local == null) return input;
    return '\u2066${local.substring(0, 4)} ${local.substring(4, 7)} '
        '${local.substring(7)}\u2069';
  }

  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) return texts.phoneRequired;
    if (toE164(value) != null) return null;
    if (!_prefix.hasMatch(_clean(value))) {
      return texts.phoneWrongPrefix;
    }
    if (_digitCount(value) > length) {
      return texts.phoneTooLong(length);
    }
    return invalidMessage;
  }

  /// Blocks a 12th digit. A valid number pasted with its country code is
  /// rewritten to the local 11 digits instead of being cut short.
  static final TextInputFormatter inputFormatter =
      TextInputFormatter.withFunction((oldValue, newValue) {
        if (_digitCount(newValue.text) <= length) return newValue;
        final e164 = toE164(newValue.text);
        if (e164 == null) return oldValue;
        final local = e164.substring(2);
        return TextEditingValue(
          text: local,
          selection: TextSelection.collapsed(offset: local.length),
        );
      });

  static String _clean(String input) =>
      toLatinDigits(input).replaceAll(_separators, '');

  static int _digitCount(String input) =>
      RegExp(r'\d').allMatches(toLatinDigits(input)).length;

  static String toLatinDigits(String input) => input.replaceAllMapped(
    RegExp('[٠-٩]'),
    (match) => '${match[0]!.codeUnitAt(0) - '٠'.codeUnitAt(0)}',
  );
}
