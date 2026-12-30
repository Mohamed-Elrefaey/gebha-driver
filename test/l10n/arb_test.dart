import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The names in [message], such as `count` in `{count, plural, other{x}}`.
Set<String> placeholdersOf(String message) => {
  for (final match in RegExp(
    r'\{\s*([a-zA-Z]\w*)\s*(?:\}|,\s*(?:plural|select))',
  ).allMatches(message))
    match[1]!,
};

Map<String, Object?> readArb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

Map<String, String> messagesOf(Map<String, Object?> arb) => {
  for (final MapEntry(:key, :value) in arb.entries)
    if (!key.startsWith('@')) key: value! as String,
};

/// Files that keep Arabic text, and why.
const Map<String, String> arabicAllowed = {
  'lib/core/l10n/place_texts.dart': 'reads the Arabic addresses',
  'lib/core/utils/egyptian_phone.dart':
      'reads the Arabic digits that a user types',
  'lib/features/orders/data/repo/orders_data_source_imp.dart':
      'a complaint is stored for the support, who read Arabic',
};

/// [source] without its comments. A `//` inside a text, such as a link, is
/// not a comment.
String withoutComments(String source) => source.replaceAllMapped(
  RegExp(
    r"""('(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*")|//[^\n]*|/\*.*?\*/""",
    dotAll: true,
  ),
  (match) => match[1] ?? '',
);

void main() {
  final arabic = readArb('ar');
  final arabicTexts = messagesOf(arabic);
  final englishTexts = messagesOf(readArb('en'));

  test('both languages have the same messages, and none is empty', () {
    final arabicKeys = arabicTexts.keys.toSet();
    final englishKeys = englishTexts.keys.toSet();
    expect(arabicKeys.difference(englishKeys), isEmpty, reason: 'English');
    expect(englishKeys.difference(arabicKeys), isEmpty, reason: 'Arabic');
    for (final texts in [arabicTexts, englishTexts]) {
      expect(texts.values.where((text) => text.trim().isEmpty), isEmpty);
    }
  });

  test('both languages use the placeholders that are declared', () {
    for (final MapEntry(:key, value: message) in arabicTexts.entries) {
      final declared = switch (arabic['@$key']) {
        {'placeholders': final Map<String, Object?> placeholders} =>
          placeholders.keys.toSet(),
        _ => <String>{},
      };
      expect(placeholdersOf(message), declared, reason: 'Arabic $key');
      expect(
        placeholdersOf(englishTexts[key] ?? ''),
        declared,
        reason: 'English $key',
      );
    }
  });

  test('no Arabic text is written in the code', () {
    final letters = RegExp(r'[\u0600-\u06FF]');
    final found = <String>{
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          if (file.path.replaceAll(r'\', '/') case final path
              when !path.startsWith('lib/l10n/') &&
                  letters.hasMatch(withoutComments(file.readAsStringSync())))
            path,
    };
    // Equal, so a file that no longer needs its place leaves the list.
    expect(found, arabicAllowed.keys.toSet());
  });

  test('the check for Arabic text ignores only comments', () {
    expect(withoutComments("a('x // y'); // z"), "a('x // y'); ");
    expect(withoutComments('/* a */b'), 'b');
  });
}
