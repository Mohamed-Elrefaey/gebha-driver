import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Says that some jobs are frozen, and opens them.
class FrozenCard extends StatelessWidget {
  const FrozenCard({super.key, required this.amount});

  /// The part of the balance that is frozen. It may be zero.
  final int amount;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.pushNamed(context, AppRoutes.frozen),
      color: context.colors.warningSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Text(context.l10n.frozenCardTitle, style: context.text.heading),
          if (amount != 0)
            Text(
              amount < 0
                  ? context.l10n.frozenOwed(formatPrice(-amount))
                  : context.l10n.frozenDue(formatPrice(amount)),
              style: context.text.body,
            ),
          Text(context.l10n.frozenCardNote, style: context.text.caption),
          Text(
            context.l10n.frozenCardAction,
            style: context.text.bodyBold.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
