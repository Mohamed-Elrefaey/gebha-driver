import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_progress.dart';
import 'package:material_ui/material_ui.dart';

/// The progress, one card, its rules and the button.
class SignupSkeleton extends StatelessWidget {
  const SignupSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.lg,
          children: [
            SkeletonLine(style: AppTextStyles.caption, width: 80),
            SkeletonBox(height: SignupProgress.barHeight),
            Center(
              child: SkeletonLine(style: AppTextStyles.heading, width: 160),
            ),
            SkeletonBox(height: 200, radius: AppRadius.lg),
            SkeletonBox(height: 110, radius: AppRadius.lg),
            SkeletonBox(height: AppSizes.control, radius: AppRadius.md),
          ],
        ),
      ),
    );
  }
}
