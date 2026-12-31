import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/debt_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Says what the driver owes: a line while it is small, and a red card once it
/// stops new orders. Nothing shows without a debt, or when it is not known.
class DebtNotice extends StatelessWidget {
  const DebtNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DebtCubit, BaseState<WalletDebt>?>(
      builder: (context, state) => switch (state) {
        SuccessState(:final data) when data.stopsWork => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _StoppedCard(owed: data.owed),
        ),
        SuccessState(:final data) when data.owed > 0 => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _DebtLine(debt: data),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _StoppedCard extends StatelessWidget {
  const _StoppedCard({required this.owed});

  final int owed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: null,
      color: colors.dangerSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            context.l10n.debtStopsTitle,
            style: context.text.heading.copyWith(color: colors.danger),
          ),
          Text(
            context.l10n.debtStopsMessage(formatPrice(owed)),
            style: context.text.body,
          ),
          CustomButton(
            title: context.l10n.payDebt,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.deposit,
              arguments: owed,
            ),
          ),
        ],
      ),
    );
  }
}

class _DebtLine extends StatelessWidget {
  const _DebtLine({required this.debt});

  final WalletDebt debt;

  @override
  Widget build(BuildContext context) {
    final owed = formatPrice(debt.owed);
    return Row(
      spacing: AppSpacing.tight,
      children: [
        Icon(
          Icons.info_outline,
          size: AppSizes.statusIcon,
          color: context.colors.warning,
        ),
        Expanded(
          child: Text(switch (debt.limit) {
            final limit? => context.l10n.debtNotice(owed, formatPrice(limit)),
            null => context.l10n.debtNoticeNoLimit(owed),
          }, style: context.text.caption),
        ),
      ],
    );
  }
}
