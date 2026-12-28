import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:material_ui/material_ui.dart';

/// The cards of a list of errands or offers, while they load.
class ErrandListSkeleton extends StatelessWidget {
  const ErrandListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        spacing: AppSpacing.card,
        children: [_CardSkeleton(), _CardSkeleton(), _CardSkeleton()],
      ),
    );
  }
}

/// The request card and the card below it on the details screen.
class ErrandSkeleton extends StatelessWidget {
  const ErrandSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        spacing: AppSpacing.card,
        children: [_CardSkeleton(), _CardSkeleton()],
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          SkeletonLine(style: AppTextStyles.bodyBold, width: 180),
          SkeletonLine(style: AppTextStyles.caption, width: 130),
          SkeletonLine(style: AppTextStyles.title, width: 90),
          SkeletonLine(style: AppTextStyles.caption, width: 220),
        ],
      ),
    );
  }
}
