import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for a card of [lines] short lines under a heading.
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.lines});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.tight,
        children: [
          SkeletonLine(style: AppTextStyles.heading, width: 140),
          for (var i = 0; i < lines; i++)
            SkeletonLine(style: AppTextStyles.body, width: 200),
        ],
      ),
    );
  }
}

/// The balance, the totals and the newest entries.
class WalletSkeleton extends StatelessWidget {
  const WalletSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.card,
        children: [
          _SkeletonCard(lines: 2),
          _SkeletonCard(lines: 2),
          _SkeletonCard(lines: 4),
          _SkeletonCard(lines: 4),
        ],
      ),
    );
  }
}

/// The first entries of the statement, or [count] more.
class StatementSkeleton extends StatelessWidget {
  const StatementSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.card,
        children: [
          for (var i = 0; i < count; i++) const _SkeletonCard(lines: 4),
        ],
      ),
    );
  }
}
