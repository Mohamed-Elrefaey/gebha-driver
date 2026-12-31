import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/live_pages_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings_period.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/next_page.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/earnings_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/earnings_entries_cubit.dart';
import 'package:material_ui/material_ui.dart';

extension on EarningsPeriod {
  String label(AppLocalizations l10n) => switch (this) {
    EarningsPeriod.today => l10n.today,
    EarningsPeriod.week => l10n.thisWeek,
    EarningsPeriod.month => l10n.thisMonth,
    EarningsPeriod.year => l10n.lastYear,
  };
}

/// What the driver earned in a period, and the jobs it came from.
class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  void _show(EarningsPeriod period) {
    final cubit = context.read<EarningsCubit>();
    if (period == cubit.period) return;
    setState(() => unawaited(cubit.show(period)));
    context.read<EarningsEntriesCubit>().show(period);
  }

  Future<void> _refresh() {
    context.read<EarningsEntriesCubit>().load();
    return context.read<EarningsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final chosen = context.read<EarningsCubit>().period;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: context.l10n.earningsTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final period in EarningsPeriod.values)
                    ChoiceChip(
                      label: Text(period.label(context.l10n)),
                      selected: period == chosen,
                      onSelected: (_) => _show(period),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child:
                    BlocBuilder<
                      EarningsEntriesCubit,
                      BaseState<PagedItems<LedgerEntry>>?
                    >(
                      builder: (context, state) {
                        final rows = [
                          const _Totals(),
                          Text(
                            context.l10n.earningsJobs,
                            style: context.text.heading,
                          ),
                          ..._jobs(context, state),
                        ];
                        return ListView.builder(
                          // A new period starts at the top.
                          key: ValueKey(chosen),
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(AppSpacing.xl).add(
                            EdgeInsets.only(
                              bottom: MediaQuery.paddingOf(context).bottom,
                            ),
                          ),
                          itemCount: rows.length,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.card,
                            ),
                            child: rows[index],
                          ),
                        );
                      },
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _jobs(
    BuildContext context,
    BaseState<PagedItems<LedgerEntry>>? state,
  ) {
    final cubit = context.read<EarningsEntriesCubit>();
    switch (state) {
      case null || LoadingState():
        return [const StatementSkeleton()];
      case ErrorState(:final error):
        return [TabError(message: error, onRetry: cubit.load)];
      case SuccessState(:final data):
        final jobs = data.items.where((entry) => entry.type.isJob);
        return [
          if (jobs.isEmpty && !data.hasMore && !data.isLoadingMore)
            EmptyState(
              icon: AppIcons.receipt,
              title: context.l10n.earningsJobsEmpty,
            ),
          // The entry of an order has the price of the items in it too.
          if (jobs.isNotEmpty)
            Text(context.l10n.earnedNote, style: context.text.caption),
          for (final entry in jobs)
            LedgerEntryCard(
              key: ValueKey(entry.id),
              entry: entry,
              time: formatOrderTime(entry.createdAt),
            ),
          if (data.moreError case final error?)
            InlineError(message: error, onRetry: cubit.loadMore)
          else if (data.hasMore || data.isLoadingMore)
            // Counts what is left out too, so every page asks for the next.
            NextPage(key: ValueKey(data.items.length), load: cubit.loadMore),
        ];
    }
  }
}

class _Totals extends StatelessWidget {
  const _Totals();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EarningsCubit, BaseState<Earnings>?>(
        builder: (context, state) => switch (state) {
          null || LoadingState() => const StatementSkeleton(count: 1),
          ErrorState(:final error) => TabError(
            message: error,
            onRetry: context.read<EarningsCubit>().load,
          ),
          SuccessState(:final data) => _card(context, data),
        },
      );

  Widget _card(BuildContext context, Earnings earnings) {
    final l10n = context.l10n;
    return OrderSection(
      title: l10n.earningsNet,
      children: [
        Text(formatPrice(earnings.net), style: context.text.title),
        const Divider(),
        for (final (label, value) in [
          (l10n.earningsOrders, ltr('${earnings.orders}')),
          (l10n.earningsErrands, ltr('${earnings.errands}')),
          (l10n.earningsDeliveryFees, formatPrice(earnings.deliveryFees)),
          (l10n.earningsErrandsTotal, formatPrice(earnings.errandsTotal)),
          (l10n.earningsBonuses, formatPrice(earnings.bonuses)),
          (l10n.earningsCommission, formatPrice(earnings.commission)),
        ])
          OrderRow(label: label, value: value),
        Text(l10n.earningsNote, style: context.text.caption),
      ],
    );
  }
}
