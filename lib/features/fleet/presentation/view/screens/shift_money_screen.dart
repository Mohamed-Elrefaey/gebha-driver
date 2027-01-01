import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/money_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_card.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_sheets.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_tasks_banner.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_workday.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/add_shift_task_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/confirm_settlement_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_money_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_records_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_tasks_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The sums of the shift, what was written down in it, and its confirmation.
class ShiftMoneyScreen extends StatelessWidget {
  const ShiftMoneyScreen({super.key});

  Future<void> _add(
    BuildContext context,
    Future<ShiftTask?> Function(BuildContext context) ask,
  ) async {
    final task = await ask(context);
    if (task == null || !context.mounted) return;
    await context.read<AddShiftTaskCubit>().add(task);
    if (!context.mounted) return;
    AppToast.show(context, context.l10n.requestSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shift = context.watch<ShiftCubit>().state;
    final status = shift is SuccessState<Shift> ? shift.data.status : null;
    return MultiBlocListener(
      listeners: [
        // An admin's answer changes the sums.
        BlocListener<ShiftRecordsCubit, BaseState<ShiftRecords>?>(
          listener: (context, _) => context.read<ShiftMoneyCubit>().load(),
        ),
        BlocListener<ConfirmSettlementCubit, BaseState<void>?>(
          listener: (context, state) {
            switch (state) {
              case null || LoadingState():
                break;
              case ErrorState(:final error):
                AppToast.show(context, error, tone: BannerTone.danger);
                context.read<ShiftMoneyCubit>().load();
              case SuccessState():
                AppToast.show(
                  context,
                  context.l10n.confirmedAccounts,
                  tone: BannerTone.success,
                );
                context.read<ShiftMoneyCubit>().load();
            }
          },
        ),
        BlocListener<AddShiftTaskCubit, BaseState<void>?>(
          listener: (context, state) {
            if (state case ErrorState(:final error)) {
              AppToast.show(context, error, tone: BannerTone.danger);
            }
          },
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: l10n.moneyTitle),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: context.read<ShiftMoneyCubit>().load,
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    children: [
                      const ShiftTasksBanner(),
                      const SizedBox(height: AppSpacing.lg),
                      _Sums(isSettling: status == ShiftStatus.settling),
                      const SizedBox(height: AppSpacing.lg),
                      CustomButton(
                        title: l10n.addExpense,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.shiftExpense,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      CustomButton(
                        title: l10n.askApproval,
                        kind: ButtonKind.secondary,
                        onTap: () => _add(context, askForApproval),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      CustomButton(
                        title: l10n.handCash,
                        kind: ButtonKind.secondary,
                        onTap: () => _add(context, askForDeposit),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      const _Records(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sums extends StatelessWidget {
  const _Sums({required this.isSettling});

  final bool isSettling;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ShiftMoneyCubit, BaseState<ShiftMoney>?>(
        builder: (context, state) => switch (state) {
          null || LoadingState() => const Skeleton(
            child: Column(
              spacing: AppSpacing.sm,
              children: [
                SkeletonBox(height: AppSizes.control),
                SkeletonBox(height: AppSizes.control),
                SkeletonBox(height: AppSizes.control),
              ],
            ),
          ),
          ErrorState(:final error) => TabError(
            message: error,
            onRetry: context.read<ShiftMoneyCubit>().load,
          ),
          SuccessState(:final data) => _sums(context, data),
        },
      );

  Widget _sums(BuildContext context, ShiftMoney money) {
    final l10n = context.l10n;
    // Nothing shows for a sum that is zero, but the ones that always matter.
    (String, String)? row(String name, int amount) =>
        amount == 0 ? null : (name, formatPrice(amount));
    final queue = context.watch<ShiftTasksCubit>().state;
    final isWaiting =
        queue is SuccessState<TaskQueue> && queue.data.tasks.isNotEmpty;
    final pending = money.pendingExpenses + money.pendingDeposits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        CashLimitBanner(money.cashState),
        ShiftCard(
          icon: Icons.payments_outlined,
          title: l10n.moneyCard,
          details: [
            ?row(l10n.moneyOpeningFloat, money.openingFloat),
            (l10n.moneyFares, formatPrice(money.cashFares)),
            ?row(l10n.moneyWalletFares, money.walletFares),
            ?row(l10n.moneyFees, money.cashFees),
            ?row(l10n.moneyDiscounts, -money.cashDiscounts),
            ?row(l10n.moneyGoodsCollected, money.goodsCollected),
            ?row(l10n.moneyGoodsPaid, -money.goodsPaid),
            ?row(l10n.moneyFuel, -money.fuel),
            ?row(l10n.moneyOtherExpenses, -money.otherExpenses),
            ?row(l10n.moneyDeposited, -money.deposited),
            (l10n.moneyExpectedCash, formatPrice(money.expectedCash)),
            (l10n.moneyShare, formatPrice(money.driverShare)),
            money.settlement < 0
                ? (l10n.moneyYouGet, formatPrice(-money.settlement))
                : (l10n.moneyYouPay, formatPrice(money.settlement)),
            ?switch (money.cashLimit) {
              final limit? => (l10n.moneyCashLimit, formatPrice(limit)),
              null => null,
            },
          ],
        ),
        if (pending > 0)
          Text(
            l10n.moneyPending(money.pendingExpenses, money.pendingDeposits),
            style: context.text.caption,
          ),
        if (isSettling)
          if (money.isConfirmed)
            Text(l10n.confirmedAccounts, style: context.text.bodyBold)
          else
            CustomButton(
              title: l10n.confirmAccounts,
              isLoading:
                  context.watch<ConfirmSettlementCubit>().state is LoadingState,
              // The sums are not whole while something is not in them yet.
              onTap: pending > 0 || isWaiting
                  ? null
                  : () => context.read<ConfirmSettlementCubit>().confirm(money),
            ),
      ],
    );
  }
}

class _Records extends StatelessWidget {
  const _Records();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ShiftRecordsCubit, BaseState<ShiftRecords>?>(
      builder: (context, state) => switch (state) {
        null || LoadingState() => const Skeleton(
          child: SkeletonBox(height: AppSizes.control),
        ),
        ErrorState(:final error) => TabError(
          message: error,
          onRetry: context.read<ShiftRecordsCubit>().load,
        ),
        SuccessState(:final data) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            for (final (title, records) in [
              (l10n.expensesSection, data.expenses),
              (l10n.approvalsSection, data.approvals),
              (l10n.depositsSection, data.deposits),
            ]) ...[
              Text(title, style: context.text.heading),
              if (records.isEmpty)
                Text(l10n.nothingYet, style: context.text.caption),
              for (final record in records) _Record(record),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      },
    );
  }
}

class _Record extends StatelessWidget {
  const _Record(this.record);

  final ShiftRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Text(switch (record.type) {
                  final type? =>
                    '${type.label(l10n)} · ${formatPrice(record.amount)}',
                  null => formatPrice(record.amount),
                }, style: context.text.bodyBold),
              ),
              StatusChip(
                label: record.status.label(l10n),
                tone: record.status.tone,
              ),
            ],
          ),
          if (record.createdAt case final time?)
            Text(formatOrderTime(time), style: context.text.caption),
          if (record.reason case final reason?)
            Text(reason, style: context.text.caption),
        ],
      ),
    );
  }
}
