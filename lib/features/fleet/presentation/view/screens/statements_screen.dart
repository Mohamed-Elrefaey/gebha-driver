import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/scores_section.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_card.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/statements_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The monthly statements and the closed shifts, as the server wrote them.
class StatementsScreen extends StatelessWidget {
  const StatementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: l10n.statementsTitle),
            Expanded(
              child: BlocBuilder<StatementsCubit, BaseState<Statements>?>(
                builder: (context, state) => ListView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  children: [
                    const ScoresSection(),
                    const SizedBox(height: AppSpacing.xl),
                    ...switch (state) {
                      null || LoadingState() => const [
                        Skeleton(
                          child: Column(
                            spacing: AppSpacing.sm,
                            children: [
                              SkeletonBox(height: AppSizes.control),
                              SkeletonBox(height: AppSizes.control),
                            ],
                          ),
                        ),
                      ],
                      ErrorState(:final error) => [
                        TabError(
                          message: error,
                          onRetry: context.read<StatementsCubit>().load,
                        ),
                      ],
                      SuccessState(:final data) => [
                        Text(l10n.monthStatements, style: context.text.heading),
                        const SizedBox(height: AppSpacing.sm),
                        if (data.months.isEmpty)
                          Text(l10n.nothingYet, style: context.text.caption),
                        for (final month in data.months) ...[
                          _Month(month),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        Text(l10n.closedShifts, style: context.text.heading),
                        const SizedBox(height: AppSpacing.sm),
                        if (data.shifts.isEmpty)
                          Text(l10n.nothingYet, style: context.text.caption),
                        for (final shift in data.shifts) ...[
                          _Shift(shift),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    },
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month(this.month);

  final MonthStatement month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShiftCard(
      icon: month.isPaid ? Icons.check_circle_outline : Icons.schedule,
      title:
          '${ltr(month.month)} · '
          '${month.isPaid ? l10n.monthPaid : l10n.monthDraft}',
      details: [
        (l10n.monthSalary, formatPrice(month.salary)),
        (l10n.monthBonus, formatPrice(month.bonus)),
        (l10n.monthCarried, formatPrice(month.carried)),
        (l10n.monthTotal, formatPrice(month.total)),
        (l10n.monthSharesPaid, formatPrice(month.sharesPaid)),
        (l10n.monthShiftCount, ltr('${month.shiftCount}')),
        if (month.paymentReference case final reference?)
          (l10n.paymentReference, ltr(reference)),
      ],
    );
  }
}

class _Shift extends StatelessWidget {
  const _Shift(this.shift);

  final ShiftSettlementRecord shift;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = DateTime.tryParse(shift.day);
    return ShiftCard(
      icon: shift.isCorrection ? Icons.edit_outlined : Icons.two_wheeler,
      title: [
        if (day != null) formatDay(day),
        if (shift.isCorrection) l10n.correction,
      ].join(' · '),
      details: [
        if (!shift.isCorrection) (l10n.sharePaid, formatPrice(shift.sharePaid)),
        if (shift.received case final received?)
          (l10n.cashReceived, formatPrice(received)),
        if (shift.carried != 0) (l10n.monthCarried, formatPrice(shift.carried)),
        if (shift.reason case final reason?) (l10n.expenseNote, reason),
      ],
    );
  }
}
