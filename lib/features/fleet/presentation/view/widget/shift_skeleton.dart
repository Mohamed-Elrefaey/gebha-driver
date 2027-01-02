import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:material_ui/material_ui.dart';

/// Laid out like a shift that is loaded.
class ShiftSkeleton extends StatelessWidget {
  const ShiftSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        AppCard(
          onTap: null,
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              SkeletonBox(
                width: AppSizes.emptyIcon,
                height: AppSizes.emptyIcon,
                radius: AppSizes.emptyIcon / 2,
              ),
              SkeletonLine(style: AppTextStyles.heading, width: 120),
              SkeletonLine(style: AppTextStyles.caption, width: 200),
            ],
          ),
        ),
        _Lines(count: 4, height: AppSizes.iconTile / 2),
        _Lines(count: 3, height: AppSpacing.lg),
        _Lines(count: 2, height: AppSpacing.lg),
      ],
    ),
  );
}

class _Lines extends StatelessWidget {
  const _Lines({required this.count, required this.height});

  final int count;
  final double height;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: null,
    child: Column(
      spacing: AppSpacing.md,
      children: [for (var i = 0; i < count; i++) SkeletonBox(height: height)],
    ),
  );
}
