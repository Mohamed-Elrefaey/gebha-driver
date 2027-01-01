import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:material_ui/material_ui.dart';

/// The way of a shift, from taking the vehicle to the review of the management.
class ShiftSteps extends StatelessWidget {
  const ShiftSteps({super.key, required this.status});

  /// Of a shift that is open. The others have no step that is now.
  final ShiftStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [
      (ShiftStatus.awaitingPickup, l10n.shiftStepPickup),
      (ShiftStatus.active, l10n.shiftStepWork),
      (ShiftStatus.returning, l10n.shiftStepReturn),
      (ShiftStatus.settling, l10n.shiftStepReview),
    ];
    return AppCard(
      onTap: null,
      child: Column(
        spacing: AppSpacing.md,
        children: [
          for (final (step, title) in steps)
            _Step(title: title, order: step.index.compareTo(status.index)),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.title, required this.order});

  final String title;

  /// Negative when it is done, 0 now, and positive when it is later.
  final int order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, tone, state) = switch (order) {
      < 0 => (Icons.check_circle, ChipTone.success, l10n.shiftStepDone),
      0 => (Icons.schedule, ChipTone.warning, l10n.shiftStepNow),
      _ => (
        Icons.radio_button_unchecked,
        ChipTone.neutral,
        l10n.shiftStepLater,
      ),
    };
    return MergeSemantics(
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Icon(icon, color: tone.of(context.colors).$2),
          Expanded(
            child: Text(
              title,
              style: order == 0 ? context.text.bodyBold : context.text.body,
            ),
          ),
          Text(state, style: context.text.caption),
        ],
      ),
    );
  }
}
