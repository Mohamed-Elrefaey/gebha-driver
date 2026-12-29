import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:material_ui/material_ui.dart';

/// The balance and which way the money goes.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (meaning, explanation, color) = switch (wallet.balance) {
      < 0 => (
        'عليك للشركة',
        'ده من الكاش اللي معاك، وهو حق الشركة.',
        colors.warningSoft,
      ),
      > 0 => (
        'ليك عند الشركة',
        'دي فلوس الشركة لسه هتدهالك.',
        colors.successSoft,
      ),
      _ => ('حسابك خالص', 'مفيش فلوس عليك ولا ليك.', colors.surface),
    };
    return AppCard(
      onTap: null,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Text(meaning, style: context.text.heading),
          Text(formatPrice(wallet.balance.abs()), style: context.text.title),
          Text(explanation, style: context.text.caption),
        ],
      ),
    );
  }
}
