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
          Text('في حركات متجمّدة', style: context.text.heading),
          if (amount != 0)
            Text(
              'من رصيدك ${formatPrice(amount.abs())} '
              '${amount < 0 ? 'عليك' : 'ليك'} متجمّدين.',
              style: context.text.body,
            ),
          Text(
            'مش هتدخل في التسوية لحد ما الشركة تراجعها.',
            style: context.text.caption,
          ),
          Text(
            'شوفها وشوف السبب',
            style: context.text.bodyBold.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
