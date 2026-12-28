import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

enum BannerTone {
  info(AppColors.primarySoft, AppColors.primary),
  success(AppColors.successSoft, AppColors.success),
  warning(AppColors.warningSoft, AppColors.warning),
  danger(AppColors.dangerSoft, AppColors.danger);

  const BannerTone(this.background, this.foreground);
  final Color background;
  final Color foreground;

  /// The background and foreground in the current theme.
  (Color, Color) of(AppPalette colors) => switch (this) {
    info => (colors.primarySoft, colors.primary),
    success => (colors.successSoft, colors.success),
    warning => (colors.warningSoft, colors.warning),
    danger => (colors.dangerSoft, colors.danger),
  };
}

/// Inline notice with a colored title and a short message.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.title,
    required this.message,
    this.tone = BannerTone.info,
  });

  final String title;
  final String message;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = tone.of(context.colors);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            title,
            style: context.text.captionBold.copyWith(color: foreground),
          ),
          Text(message, style: context.text.caption),
        ],
      ),
    );
  }
}
