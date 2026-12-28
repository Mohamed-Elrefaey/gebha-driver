import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

/// Tappable rounded card. It has a border only on the white background.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.onTap,
    required this.child,
    this.color,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// The surface color when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = this.color ?? colors.surface;
    final hasBorder = color == colors.surface;
    // Figma puts the border outside the padding, Flutter draws it inside.
    final border = hasBorder ? 1.0 : 0.0;
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: hasBorder ? BorderSide(color: colors.line) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.card + border,
            vertical: AppSpacing.md + border,
          ),
          child: child,
        ),
      ),
    );
  }
}
