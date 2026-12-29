import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:gebha_driver/features/wallet/domain/entities/statement_period.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/frozen_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/statement_cubit.dart';
import 'package:material_ui/material_ui.dart';

extension on StatementPeriod {
  String get label => switch (this) {
    StatementPeriod.today => 'النهاردة',
    StatementPeriod.week => 'الأسبوع ده',
    StatementPeriod.month => 'الشهر ده',
    StatementPeriod.all => 'الكل',
  };
}

/// Every entry of a period, grouped by day.
class StatementScreen extends StatefulWidget {
  const StatementScreen({super.key});

  @override
  State<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends State<StatementScreen> {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StatementCubit>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(title: 'كشف الحساب'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final period in StatementPeriod.values)
                    ChoiceChip(
                      label: Text(period.label),
                      selected: period == cubit.period,
                      onSelected: (_) {
                        if (period == cubit.period) return;
                        setState(() => cubit.show(period));
                      },
                    ),
                ],
              ),
            ),
            Expanded(
              // The marks of the frozen jobs; the list works without them.
              child: BlocBuilder<FrozenCubit, BaseState<List<LedgerEntry>>?>(
                builder: (context, frozen) =>
                    BlocBuilder<
                      StatementCubit,
                      BaseState<PagedItems<LedgerEntry>>?
                    >(
                      builder: (context, state) => _list(context, state, {
                        if (frozen case SuccessState(:final data))
                          for (final entry in data)
                            entry.id: entry.frozenReason,
                      }),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    BaseState<PagedItems<LedgerEntry>>? state,
    Map<String, String?> reasons,
  ) {
    final cubit = context.read<StatementCubit>();
    final rows = switch (state) {
      null || LoadingState() => <Widget>[const StatementSkeleton()],
      ErrorState(:final error) => [
        TabError(message: error, onRetry: cubit.load),
      ],
      SuccessState(:final data) => [
        if (data.items.isEmpty && !data.hasMore)
          const EmptyState(
            icon: AppIcons.receipt,
            title: 'مفيش حركات في المدة دي',
          ),
        ..._byDay(context, data.items, reasons),
        if (data.moreError case final error?)
          InlineError(message: error, onRetry: cubit.loadMore)
        else if (data.hasMore || data.isLoadingMore)
          // A new one for every page, so each asks once for the next.
          _NextPage(key: ValueKey(data.items.length), load: cubit.loadMore),
      ],
    };
    return ListView.builder(
      // A new period starts at the top.
      key: ValueKey(cubit.period),
      padding: const EdgeInsets.all(AppSpacing.xl)
          .add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
      itemCount: rows.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.card),
        child: rows[index],
      ),
    );
  }

  /// The entries with the day above the first of each.
  List<Widget> _byDay(
    BuildContext context,
    List<LedgerEntry> entries,
    Map<String, String?> reasons,
  ) {
    DateTime? day;
    return [
      for (final entry in entries) ...[
        if (day != (day = DateUtils.dateOnly(entry.createdAt)))
          Text(formatDay(entry.createdAt), style: context.text.heading),
        LedgerEntryCard(
          key: ValueKey(entry.id),
          entry: entry,
          time: formatTime(entry.createdAt),
          frozenReason: reasons[entry.id],
        ),
      ],
    ];
  }
}

/// Reads the next page when the list is scrolled near its end.
class _NextPage extends StatefulWidget {
  const _NextPage({super.key, required this.load});

  final VoidCallback load;

  @override
  State<_NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<_NextPage> {
  @override
  void initState() {
    super.initState();
    // The list builds this only near the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.load();
    });
  }

  @override
  Widget build(BuildContext context) => const StatementSkeleton(count: 1);
}
