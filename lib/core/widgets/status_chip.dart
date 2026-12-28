import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

enum ChipTone {
  neutral,
  brand,
  success,
  warning,
  danger;

  /// The background and foreground in the current theme.
  (Color, Color) of(AppPalette colors) => switch (this) {
    neutral => (colors.muted, colors.inkSecondary),
    brand => (colors.primarySoft, colors.primary),
    success => (colors.successSoft, colors.success),
    warning => (colors.warningSoft, colors.warning),
    danger => (colors.dangerSoft, colors.danger),
  };
}

/// Small pill that shows an order status.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = ChipTone.neutral,
  });

  final String label;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = tone.of(context.colors);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: context.text.captionBold.copyWith(color: foreground),
      ),
    );
  }
}
