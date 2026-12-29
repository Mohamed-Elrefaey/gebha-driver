import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:gebha_driver/features/wallet/presentation/view/widget/frozen_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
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
        onRefresh: cubit.refresh,
        child: BlocBuilder<WalletCubit, BaseState<WalletView>?>(
          builder: (context, state) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.xl).add(
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            ),
            children: [
              Text('المحفظة', style: context.text.title),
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
      // Decided by the entries: the amount is zero for jobs that moved none.
      if (view.frozen.isNotEmpty) ...[
        FrozenCard(amount: wallet.frozen),
        const SizedBox(height: AppSpacing.card),
      ],
      OrderSection(
        title: 'إجمالي كل شغلك',
        children: [
          OrderRow(label: 'مستحقاتك', value: formatPrice(wallet.earned)),
          OrderRow(label: 'العمولة', value: formatPrice(wallet.commission)),
          OrderRow(label: 'كاش حصّلته', value: formatPrice(wallet.cash)),
          Text(
            'مستحقاتك فيها تمن الحاجات اللي دفعته للمحلات.',
            style: context.text.caption,
          ),
          Text(
            'دي أرقام من أول ما اشتغلت، ورصيدك بيتغيّر كمان بالتسويات.',
            style: context.text.caption,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      Text('آخر الحركات', style: context.text.heading),
      const SizedBox(height: AppSpacing.md),
      if (view.newest.isEmpty)
        const EmptyState(
          icon: AppIcons.receipt,
          title: 'مفيش حركات لسه',
          message: 'أول ما تخلّص طلب أو خدمة هيظهر حسابها هنا.',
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
        title: 'كشف الحساب',
        kind: ButtonKind.secondary,
        onTap: () => Navigator.pushNamed(context, AppRoutes.statement),
      ),
    ];
  }
}
