import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

/// [danger] is the destructive button.
enum ButtonKind { primary, secondary, ghost, danger }

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.title,
    required this.onTap,
    this.kind = ButtonKind.primary,
    this.width = double.infinity,
    this.isLoading = false,
  });

  final String title;

  /// The button is disabled when this is null.
  final VoidCallback? onTap;
  final ButtonKind kind;

  /// Pass null to size the button to its text.
  final double? width;

  /// Shows a spinner in place of the title and ignores taps.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPressed = isLoading ? null : onTap;
    final (background, foreground) = switch (kind) {
      ButtonKind.primary => (colors.primary, colors.onPrimary),
      ButtonKind.secondary => (colors.surface, colors.inkPrimary),
      ButtonKind.ghost => (Colors.transparent, colors.primary),
      ButtonKind.danger => (colors.dangerSoft, colors.danger),
    };
    // A loading button takes no taps but keeps its own colors.
    final style = ButtonStyle(
      backgroundColor: isLoading ? WidgetStatePropertyAll(background) : null,
      foregroundColor: isLoading ? WidgetStatePropertyAll(foreground) : null,
    );
    final label = isLoading
        ? _LoadingLabel(title: title, color: foreground)
        : Text(title);
    return SizedBox(
      width: width,
      child: switch (kind) {
        ButtonKind.primary => FilledButton(
          style: style,
          onPressed: onPressed,
          child: label,
        ),
        ButtonKind.secondary => OutlinedButton(
          style: style,
          onPressed: onPressed,
          child: label,
        ),
        ButtonKind.ghost => TextButton(
          style: style,
          onPressed: onPressed,
          child: label,
        ),
        ButtonKind.danger => FilledButton(
          style: style.merge(
            FilledButton.styleFrom(
              backgroundColor: background,
              foregroundColor: foreground,
            ),
          ),
          onPressed: onPressed,
          child: label,
        ),
      },
    );
  }
}

/// Keeps the space of the title, so the button does not change its width.
class _LoadingLabel extends StatelessWidget {
  const _LoadingLabel({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.buttonLoading(title),
      child: ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(opacity: 0, child: Text(title)),
            SizedBox.square(
              dimension: AppSizes.spinner,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
