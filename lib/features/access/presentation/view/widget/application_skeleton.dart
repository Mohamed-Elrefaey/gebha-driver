import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:material_ui/material_ui.dart';

/// Laid out like a sent application.
class ApplicationSkeleton extends StatelessWidget {
  const ApplicationSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        spacing: AppSpacing.lg,
        children: [
          SkeletonLine(style: AppTextStyles.title, width: 180),
          AppCard(
            onTap: null,
            child: SizedBox(
              width: double.infinity,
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
          ),
          AppCard(
            onTap: null,
            child: Column(
              spacing: AppSpacing.md,
              children: [
                SkeletonBox(height: AppSizes.iconTile),
                SkeletonBox(height: AppSizes.iconTile),
                SkeletonBox(height: AppSizes.iconTile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
