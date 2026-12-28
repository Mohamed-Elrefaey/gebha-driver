import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:material_ui/material_ui.dart';

/// The order, a few bubbles at the bottom and the field while a chat loads.
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  static Widget _bubble(double width, {required bool isMine}) => Align(
    alignment: isMine
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: SkeletonBox(width: width, height: 60, radius: AppRadius.lg),
  );

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLine(style: AppTextStyles.bodyBold, width: 120),
              SkeletonLine(style: AppTextStyles.caption, width: 72),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          // Starts at the bottom like the chat, and never overflows.
          child: ListView(
            reverse: true,
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _bubble(160, isMine: true),
              const SizedBox(height: AppSpacing.sm),
              _bubble(200, isMine: false),
              const SizedBox(height: AppSpacing.sm),
              _bubble(120, isMine: true),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: SkeletonBox(height: AppSizes.control, radius: AppRadius.md),
        ),
      ],
    ),
  );
}
