import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:material_ui/material_ui.dart';

/// In the places of the cards of the first tab.
class OrdersBoardSkeleton extends StatelessWidget {
  const OrdersBoardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: Column(
      spacing: AppSpacing.md,
      children: [_CardSkeleton(), _CardSkeleton(), _CardSkeleton()],
    ),
  );
}

/// In the places of the sections of one order.
class OrderSkeleton extends StatelessWidget {
  const OrderSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: Column(
      spacing: AppSpacing.md,
      children: [
        _CardSkeleton(),
        _CardSkeleton(),
        SkeletonBox(height: AppSizes.control, radius: AppRadius.md),
      ],
    ),
  );
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) => const AppCard(
    onTap: null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            SkeletonBox(
              width: AppSizes.iconTile,
              height: AppSizes.iconTile,
              radius: AppRadius.md,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLine(style: AppTextStyles.bodyBold, width: 104),
                SkeletonLine(style: AppTextStyles.caption, width: 48),
              ],
            ),
          ],
        ),
        SkeletonLine(style: AppTextStyles.body, width: 180),
        Divider(),
        SkeletonLine(style: AppTextStyles.body, width: 140),
      ],
    ),
  );
}
