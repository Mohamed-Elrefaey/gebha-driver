import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

typedef Validator = String? Function(String?);

class TextFormFieldWidget extends StatefulWidget {
  const TextFormFieldWidget({
    super.key,
    required this.controller,
    required this.myValidator,
    required this.hintText,
    this.label,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.inputFormatters,
    this.title,
    this.enabled = true,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final Validator myValidator;
  final String hintText;
  final String? label;
  final TextInputType keyboardType;
  final bool isPassword;
  final List<TextInputFormatter>? inputFormatters;
  final String? title;
  final bool enabled;
  final int maxLines;

  @override
  State<TextFormFieldWidget> createState() => _TextFormFieldWidgetState();
}

class _TextFormFieldWidgetState extends State<TextFormFieldWidget> {
  late bool _obscureText = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).inputDecorationTheme;
    // Digit groups such as "0100 123 4567" get reordered in an RTL field.
    final isPhone = widget.keyboardType == TextInputType.phone;
    final direction = isPhone ? TextDirection.ltr : null;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    // FormField instead of TextFormField, so the error text lines up with the
    // field edge as in the design. Material indents its own error text.
    return FormField<String>(
      validator: (_) => widget.myValidator(widget.controller.text),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.tight,
        children: [
          if (widget.title case final title?)
            Text(title, style: context.text.captionBold),
          if (widget.label case final label?)
            Text(label, style: context.text.captionBold),
          TextField(
            controller: widget.controller,
            enabled: widget.enabled,
            onChanged: field.didChange,
            style: context.text.body,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            obscureText: _obscureText,
            maxLines: widget.maxLines,
            textDirection: direction,
            textAlign: isPhone && isRtl ? TextAlign.right : TextAlign.start,
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintTextDirection: direction,
              enabledBorder: field.hasError ? theme.errorBorder : null,
              focusedBorder: field.hasError ? theme.focusedErrorBorder : null,
              suffixIcon: widget.isPassword
                  ? IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off : Icons.visibility,
                        color: context.colors.inkTertiary,
                      ),
                      onPressed: () =>
                          setState(() => _obscureText = !_obscureText),
                    )
                  : null,
            ),
          ),
          if (field.errorText case final error?)
            Text(error, style: theme.errorStyle),
        ],
      ),
    );
  }
}
