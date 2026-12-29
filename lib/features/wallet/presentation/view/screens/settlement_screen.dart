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
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/next_page.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/settlement_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// A closed settlement and the jobs and corrections it paid.
class SettlementScreen extends StatefulWidget {
  const SettlementScreen({super.key, required this.settlement});

  /// Its entry in the statement.
  final LedgerEntry settlement;

  @override
  State<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends State<SettlementScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SettlementCubit>().open(widget.settlement.sourceId);
  }

  @override
  Widget build(BuildContext context) {
    final settlement = widget.settlement;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: context.l10n.settlementTitle),
            Expanded(
              child:
                  BlocBuilder<
                    SettlementCubit,
                    BaseState<PagedItems<LedgerEntry>>?
                  >(
                    builder: (context, state) {
                      final rows = [
                        LedgerEntryCard(
                          entry: settlement,
                          time: formatOrderTime(settlement.createdAt),
                          isLink: false,
                        ),
                        Text(
                          context.l10n.settledEntries,
                          style: context.text.heading,
                        ),
                        ..._entries(context, state),
                      ];
                      return ListView.builder(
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
          ],
        ),
      ),
    );
  }

  List<Widget> _entries(
    BuildContext context,
    BaseState<PagedItems<LedgerEntry>>? state,
  ) {
    final cubit = context.read<SettlementCubit>();
    return switch (state) {
      null || LoadingState() => [const StatementSkeleton()],
      ErrorState(:final error) => [
        TabError(message: error, onRetry: cubit.load),
      ],
      SuccessState(:final data) => [
        if (data.items.isEmpty && !data.hasMore)
          EmptyState(
            icon: AppIcons.receipt,
            title: context.l10n.settlementEmpty,
          ),
        for (final entry in data.items)
          LedgerEntryCard(
            key: ValueKey(entry.id),
            entry: entry,
            time: formatOrderTime(entry.createdAt),
          ),
        if (data.moreError case final error?)
          InlineError(message: error, onRetry: cubit.loadMore)
        else if (data.hasMore || data.isLoadingMore)
          NextPage(key: ValueKey(data.items.length), load: cubit.loadMore),
      ],
    };
  }
}
