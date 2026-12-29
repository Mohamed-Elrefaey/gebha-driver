import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/ledger_entry_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/frozen_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The frozen jobs and why each one is.
class FrozenScreen extends StatelessWidget {
  const FrozenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: context.l10n.frozenTitle),
            Expanded(
              child: BlocBuilder<FrozenCubit, BaseState<List<LedgerEntry>>?>(
                builder: (context, state) => ListView(
                  padding: const EdgeInsets.all(AppSpacing.xl).add(
                    EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                  ),
                  children: switch (state) {
                    null || LoadingState() => [const StatementSkeleton()],
                    ErrorState(:final error) => [
                      TabError(
                        message: error,
                        onRetry: context.read<FrozenCubit>().load,
                      ),
                    ],
                    SuccessState(data: []) => [
                      EmptyState(
                        icon: AppIcons.receipt,
                        title: context.l10n.frozenEmpty,
                      ),
                    ],
                    SuccessState(:final data) => [
                      for (final entry in data)
                        Padding(
                          key: ValueKey(entry.id),
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.card,
                          ),
                          child: LedgerEntryCard(
                            entry: entry,
                            time: formatOrderTime(entry.createdAt),
                            frozenReason: entry.frozenReason,
                          ),
                        ),
                    ],
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
