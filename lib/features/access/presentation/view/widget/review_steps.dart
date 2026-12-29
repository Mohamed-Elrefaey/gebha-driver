import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// The way of a sent application, which is now with the team.
class ReviewSteps extends StatelessWidget {
  const ReviewSteps({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        spacing: AppSpacing.md,
        children: [
          _Step(
            icon: Icons.check_circle,
            tone: ChipTone.success,
            title: context.l10n.reviewStepReceived,
            state: context.l10n.reviewStepDone,
          ),
          _Step(
            icon: Icons.schedule,
            tone: ChipTone.warning,
            title: context.l10n.reviewStepTeam,
            state: context.l10n.reviewStepNow,
          ),
          _Step(
            icon: Icons.radio_button_unchecked,
            tone: ChipTone.neutral,
            title: context.l10n.reviewStepActivation,
            state: context.l10n.reviewStepLater,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.tone,
    required this.title,
    required this.state,
  });

  final IconData icon;
  final ChipTone tone;
  final String title;
  final String state;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Icon(icon, color: tone.of(context.colors).$2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.bodyBold),
                Text(state, style: context.text.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
