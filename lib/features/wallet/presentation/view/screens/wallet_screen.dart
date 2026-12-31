import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/balance_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/debt_notice.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/frozen_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/debt_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/wallet_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The wallet tab.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WalletCubit>();
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () {
          context.read<DebtCubit>().load();
          return cubit.refresh();
        },
        child: BlocBuilder<WalletCubit, BaseState<WalletView>?>(
          builder: (context, state) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.xl).add(
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            ),
            children: [
              Text(context.l10n.tabWallet, style: context.text.title),
              const SizedBox(height: AppSpacing.md),
              ...switch (state) {
                null || LoadingState() => [const WalletSkeleton()],
                ErrorState(:final error) => [
                  TabError(message: error, onRetry: cubit.load),
                ],
                SuccessState(:final data) => _wallet(context, data),
              },
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _wallet(BuildContext context, WalletView view) {
    final wallet = view.wallet;
    final reasons = {
      for (final entry in view.frozen) entry.id: entry.frozenReason,
    };
    return [
      BalanceCard(wallet: wallet),
      const SizedBox(height: AppSpacing.card),
      const DebtNotice(),
      CustomButton(
        title: context.l10n.walletDeposit,
        onTap: () => Navigator.pushNamed(context, AppRoutes.deposit),
      ),
      const SizedBox(height: AppSpacing.md),
      CustomButton(
        title: context.l10n.earningsTitle,
        kind: ButtonKind.secondary,
        onTap: () => Navigator.pushNamed(context, AppRoutes.earnings),
      ),
      const SizedBox(height: AppSpacing.card),
      // Decided by the entries: the amount is zero for jobs that moved none.
      if (view.frozen.isNotEmpty) ...[
        FrozenCard(amount: wallet.frozen),
        const SizedBox(height: AppSpacing.card),
      ],
      OrderSection(
        title: context.l10n.walletAllTime,
        children: [
          OrderRow(
            label: context.l10n.earned,
            value: formatPrice(wallet.earned),
          ),
          OrderRow(
            label: context.l10n.commission,
            value: formatPrice(wallet.commission),
          ),
          OrderRow(
            label: context.l10n.cashCollected,
            value: formatPrice(wallet.cash),
          ),
          Text(context.l10n.earnedNote, style: context.text.caption),
          Text(context.l10n.walletAllTimeNote, style: context.text.caption),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      Text(context.l10n.newestEntries, style: context.text.heading),
      const SizedBox(height: AppSpacing.md),
      if (view.newest.isEmpty)
        EmptyState(
          icon: AppIcons.receipt,
          title: context.l10n.walletEmptyTitle,
          message: context.l10n.walletEmptyMessage,
        )
      else
        for (final entry in view.newest)
          Padding(
            key: ValueKey(entry.id),
            padding: const EdgeInsets.only(bottom: AppSpacing.card),
            child: LedgerEntryCard(
              entry: entry,
              time: formatOrderTime(entry.createdAt),
              frozenReason: reasons[entry.id],
            ),
          ),
      CustomButton(
        title: context.l10n.statement,
        kind: ButtonKind.secondary,
        onTap: () => Navigator.pushNamed(context, AppRoutes.statement),
      ),
    ];
  }
}
