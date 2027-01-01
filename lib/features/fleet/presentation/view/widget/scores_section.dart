import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_card.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/scores_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The score of each month, with its parts and its bonus.
class ScoresSection extends StatelessWidget {
  const ScoresSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ScoresCubit, BaseState<List<DriverScore>>?>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.scoresTitle, style: context.text.heading),
          ...switch (state) {
            null || LoadingState() => const [
              Skeleton(child: SkeletonBox(height: AppSizes.control)),
            ],
            ErrorState(:final error) => [
              InlineError(
                message: error,
                onRetry: context.read<ScoresCubit>().load,
              ),
            ],
            SuccessState(:final data) when data.isEmpty => [
              Text(l10n.nothingYet, style: context.text.caption),
            ],
            SuccessState(:final data) => [
              for (final score in data) _Score(score),
            ],
          },
        ],
      ),
    );
  }
}

class _Score extends StatelessWidget {
  const _Score(this.score);

  final DriverScore score;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String percent(int? value) =>
        value == null ? l10n.scoreNotMeasured : ltr('$value%');
    return ShiftCard(
      icon: Icons.star_outline,
      title: ltr(score.month),
      details: [
        (
          l10n.scoreTotal,
          switch (score.score) {
            final total? => ltr('$total / 100'),
            null => l10n.scoreNotMeasured,
          },
        ),
        for (final part in ScorePart.values)
          (
            switch (part) {
              ScorePart.punctuality => l10n.scorePunctuality,
              ScorePart.rating => l10n.scoreRating,
              ScorePart.speed => l10n.scoreSpeed,
              ScorePart.acceptance => l10n.scoreAcceptance,
            },
            percent(score.parts[part]),
          ),
        (l10n.scoreOrders, ltr('${score.orders}')),
        (
          l10n.monthBonus,
          switch (score.bonus) {
            final bonus? => formatPrice(bonus),
            null => l10n.scoreBonusPending,
          },
        ),
      ],
    );
  }
}
