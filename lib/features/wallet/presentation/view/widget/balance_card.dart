import 'package:gebha_driver/core/l10n/l10n.dart';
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
        context.l10n.balanceOwedTitle,
        context.l10n.balanceOwedMessage,
        colors.warningSoft,
      ),
      > 0 => (
        context.l10n.balanceDueTitle,
        context.l10n.balanceDueMessage,
        colors.successSoft,
      ),
      _ => (
        context.l10n.balanceZeroTitle,
        context.l10n.balanceZeroMessage,
        colors.surface,
      ),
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
