import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:material_ui/material_ui.dart';

/// One entry. A job opens its order or errand, and a settlement what it paid. The
/// rest open nothing, as there is no more than what is shown here.
class LedgerEntryCard extends StatelessWidget {
  const LedgerEntryCard({
    super.key,
    required this.entry,
    required this.time,
    this.frozenReason,
    this.isLink = true,
  });

  final LedgerEntry entry;

  /// When it happened, as the list around it needs it.
  final String time;

  /// Why the entry is frozen. Null when it is not.
  final String? frozenReason;

  /// False on the entry's own screen.
  final bool isLink;

  @override
  Widget build(BuildContext context) {
    final (route, Object argument) = switch (entry.type) {
      LedgerType.order => (AppRoutes.order, entry.sourceId),
      LedgerType.errand => (AppRoutes.errand, entry.sourceId),
      LedgerType.settlement => (AppRoutes.settlement, entry),
      LedgerType.correction ||
      LedgerType.bonus ||
      LedgerType.deposit => (null, entry),
    };
    return AppCard(
      onTap: route == null || !isLink
          ? null
          : () => Navigator.pushNamed(context, route, arguments: argument),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          Text(switch (entry.type) {
            LedgerType.order => context.l10n.orderNumbered(
              ltr('#${entry.orderNumber}'),
            ),
            LedgerType.errand => entry.title ?? '',
            LedgerType.settlement => context.l10n.weekSettlement,
            LedgerType.correction => context.l10n.balanceCorrection,
            LedgerType.bonus => context.l10n.bonus,
            LedgerType.deposit => context.l10n.walletDeposit,
          }, style: context.text.heading),
          Text(time, style: context.text.caption),
          ...switch (entry.type) {
            LedgerType.settlement => _settlement(context),
            LedgerType.correction ||
            LedgerType.bonus ||
            LedgerType.deposit => _change(context),
            LedgerType.order || LedgerType.errand => [
              OrderRow(
                label: context.l10n.earned,
                value: formatPrice(entry.earned),
              ),
              OrderRow(
                label: context.l10n.commission,
                value: formatPrice(entry.commission),
              ),
              OrderRow(
                label: context.l10n.cashCollected,
                value: formatPrice(entry.cash),
              ),
            ],
          },
          if (frozenReason case final reason?) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(
                label: context.l10n.frozen,
                tone: ChipTone.warning,
              ),
            ),
            if (reason.isNotEmpty)
              Text(
                entry.type.isBalanceOnly
                    ? context.l10n.freezeReason(reason)
                    : context.l10n.reasonOf(reason),
                style: context.text.body,
              ),
          ],
        ],
      ),
    );
  }

  List<Widget> _change(BuildContext context) => [
    Text(
      entry.amount > 0
          ? context.l10n.correctionAdded(formatPrice(entry.amount))
          : context.l10n.correctionTaken(formatPrice(-entry.amount)),
      style: context.text.bodyBold,
    ),
    if (entry.reason case final reason?)
      Text(switch (entry.type) {
        LedgerType.bonus => context.l10n.reasonOf(reason),
        // The driver's own words, or those of who took the money.
        LedgerType.deposit => context.l10n.depositNoteOf(reason),
        _ => context.l10n.correctionReason(reason),
      }, style: context.text.body),
  ];

  List<Widget> _settlement(BuildContext context) {
    final week = entry.weekStart!;
    final end = DateTime(week.year, week.month, week.day + 6);
    String date(DateTime day) => ltr('${day.day}/${day.month}/${day.year}');
    return [
      Text(
        context.l10n.dateRange(date(week), date(end)),
        style: context.text.body,
      ),
      Text(switch (entry.amount) {
        > 0 => context.l10n.settlementYouPaid(formatPrice(entry.amount)),
        < 0 => context.l10n.settlementCompanyPaid(formatPrice(-entry.amount)),
        _ => context.l10n.settlementNothingOwed,
      }, style: context.text.bodyBold),
      if (entry.paymentReference case final reference?)
        OrderField(label: context.l10n.paymentReference, value: ltr(reference)),
      if (isLink)
        Text(
          context.l10n.seeSettlementEntries,
          style: context.text.bodyBold.copyWith(color: context.colors.primary),
        ),
    ];
  }
}
