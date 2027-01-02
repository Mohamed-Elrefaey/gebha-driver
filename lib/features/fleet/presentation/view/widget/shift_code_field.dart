import 'dart:math';

import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:material_ui/material_ui.dart';

/// The code of a shift, written as `XXXX-XXXX` while it is typed or pasted.
class ShiftCodeField extends StatelessWidget {
  const ShiftCodeField({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  static const int length = 8;
  static const int _half = length ~/ 2;

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  /// The code without its dash.
  static String codeOf(String text) =>
      EgyptianPhone.toLatinDigits(text)
          .toUpperCase()
          .replaceAll(RegExp('[^A-Z0-9]'), '');

  static final _asCode = TextInputFormatter.withFunction((_, newValue) {
    final typed = codeOf(newValue.text);
    final code = typed.substring(0, min(typed.length, length));
    final text = code.length <= _half
        ? code
        : '${code.substring(0, _half)}-${code.substring(_half)}';
    // Where the typing was, so a letter in the middle can be corrected.
    final cursor = max(0, newValue.selection.end);
    final before = min(
      codeOf(newValue.text.substring(0, cursor)).length,
      code.length,
    );
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: before > _half ? before + 1 : before,
      ),
    );
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: true,
    autocorrect: false,
    enableSuggestions: false,
    textCapitalization: TextCapitalization.characters,
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
    textInputAction: TextInputAction.done,
    inputFormatters: [_asCode],
    onSubmitted: (_) => onSubmitted(),
    style: context.text.title,
    decoration: InputDecoration(
      hintText: 'XXXX-XXXX',
      hintTextDirection: TextDirection.ltr,
      labelText: context.l10n.shiftCode,
    ),
  );
}
