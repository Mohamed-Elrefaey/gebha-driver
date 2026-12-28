import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';

/// Boxes for a 6-digit code or password, drawn under one invisible text field, so paste, delete and SMS
/// autofill work as in any other field.
class SixDigitField extends StatefulWidget {
  const SixDigitField({
    super.key,
    required this.controller,
    this.onCompleted,
    this.autofocus = false,
    this.obscureText = false,
    this.autofillHints,
    this.enabled = true,
    this.errorText,
  });

  static const int length = 6;

  final TextEditingController controller;
  final VoidCallback? onCompleted;
  final bool autofocus;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final String? errorText;

  @override
  State<SixDigitField> createState() => _SixDigitFieldState();
}

class _SixDigitFieldState extends State<SixDigitField> {
  final _focusNode = FocusNode();

  static final _digitsOnly = TextInputFormatter.withFunction((_, newValue) {
    final digits = EgyptianPhone.toLatinDigits(newValue.text)
        .replaceAll(RegExp(r'\D'), '');
    final code = digits.substring(0, min(digits.length, SixDigitField.length));
    return TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
  });

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _moveCursorToEnd() {
    widget.controller.selection = TextSelection.collapsed(
      offset: widget.controller.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.tight,
      children: [
        _buildField(),
        if (widget.errorText case final error?) InlineError(message: error),
      ],
    );
  }

  Widget _buildField() {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.controller, _focusNode]),
              builder: (context, _) {
                final code = widget.controller.text;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    for (var i = 0; i < SixDigitField.length; i++)
                      Flexible(
                        child: _DigitBox(
                          digit: switch (i < code.length) {
                            true when widget.obscureText => '•',
                            true => code[i],
                            false => '',
                          },
                          isActive: _focusNode.hasFocus && i == code.length,
                          enabled: widget.enabled,
                          hasError: widget.errorText != null,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Positioned.fill(
            child: TextField(
              controller: widget.controller,
              enabled: widget.enabled,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              keyboardType: TextInputType.number,
              autofillHints: widget.autofillHints,
              obscureText: widget.obscureText,
              inputFormatters: [_digitsOnly],
              showCursor: false,
              style: const TextStyle(color: Colors.transparent),
              decoration: const InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onTap: _moveCursorToEnd,
              onChanged: (code) {
                if (code.length == SixDigitField.length) {
                  widget.onCompleted?.call();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DigitBox extends StatelessWidget {
  const _DigitBox({
    required this.digit,
    required this.isActive,
    required this.enabled,
    required this.hasError,
  });

  final String digit;
  final bool isActive;
  final bool enabled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(maxWidth: AppSizes.digitBoxWidth),
      height: AppSizes.digitBoxHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? colors.surface : colors.muted,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: hasError
              ? colors.danger
              : isActive
              ? colors.primary
              : colors.line,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Text(
        digit,
        style: context.text.title.copyWith(
          color: enabled ? null : colors.inkTertiary,
        ),
      ),
    );
  }
}
