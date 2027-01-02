import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// The photo, name and number.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: Column(
      children: [
        SkeletonBox(
          width: AppSizes.profilePhoto,
          height: AppSizes.profilePhoto,
          radius: AppRadius.pill,
        ),
        SizedBox(height: AppSpacing.sm),
        SkeletonBox(width: 140, height: 28),
        SizedBox(height: AppSpacing.xxs),
        SkeletonBox(width: 110, height: 18),
      ],
    ),
  );
}
