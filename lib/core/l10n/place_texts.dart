import 'dart:convert';
import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';

/// Shows an address in English. Orders and errands have their addresses in Arabic.
/// The names come from `assets/data/english_names.json`, which
/// `tool/build_places.py` of the `gebha` repo writes.
abstract final class PlaceTexts {
  static const String _file = 'assets/data/english_names.json';

  static final RegExp _comma = RegExp(r'\s*[،,]\s*');
  static final RegExp _nextTo = RegExp(r'^جنب\s+');

  /// By [_fold]. Empty until English is used for the first time.
  static Map<String, String> _names = const {};

  static Future<void> load() async {
    if (_names.isNotEmpty) return;
    try {
      // Not loadString, which starts another thread for a file of this size.
      final data = await rootBundle.load(_file);
      final names = jsonDecode(
        utf8.decode(Uint8List.sublistView(data)),
      ) as Map<String, dynamic>;
      _names = {
        for (final MapEntry(:key, :value) in names.entries)
          _fold(key): value as String,
      };
    } catch (error, stackTrace) {
      // The addresses stay in Arabic.
      log('English place names', error: error, stackTrace: stackTrace);
    }
  }

  /// [text] in the language of the app. What the customer wrote, such as the
  /// floor, stays as it is.
  static String show(String text) {
    if (texts.localeName != 'en') return text;
    final parts = _parts(text);
    // Nothing is known, so not even a comma changes.
    if (parts.every((part) => part.arabic == part.english)) return text;
    return parts.map((part) => part.english).join(', ');
  }

  static List<({String arabic, String english})> _parts(String text) {
    final words = text.split(_comma);
    final parts = <({String arabic, String english})>[];
    for (var start = 0; start < words.length;) {
      // The longest name first, since a few names have a comma.
      var end = words.length;
      String? english;
      while (end > start &&
          (english = _nameOf(words.sublist(start, end).join('، '))) == null) {
        end--;
      }
      if (english == null) end = start + 1;
      final arabic = words.sublist(start, end).join('، ');
      parts.add((arabic: arabic, english: english ?? arabic));
      start = end;
    }
    return parts;
  }

  static String? _nameOf(String part) {
    if (_names[_fold(part)] case final name?) return name;
    if (!part.startsWith(_nextTo)) return null;
    final landmark = part.replaceFirst(_nextTo, '');
    final name = _names[_fold(landmark)];
    // A landmark that has only an English name is not in the file.
    if (name == null && landmark.contains(_arabic)) return null;
    return texts.nextToPlace(name ?? landmark);
  }

  static final RegExp _arabic = RegExp('[\u0600-\u06FF]');

  /// The same name is written with and without the hamza and the dots.
  static String _fold(String name) => name
      .trim()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(_comma, ',');
}
