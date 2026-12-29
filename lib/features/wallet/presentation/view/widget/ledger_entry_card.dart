import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:material_ui/material_ui.dart';

/// One entry. A job opens its order or errand; a settlement or a correction
/// opens nothing, as drivers cannot read more than what is shown here.
class LedgerEntryCard extends StatelessWidget {
  const LedgerEntryCard({
    super.key,
    required this.entry,
    required this.time,
    this.frozenReason,
  });

  final LedgerEntry entry;

  /// When it happened, as the list around it needs it.
  final String time;

  /// Why the entry is frozen. Null when it is not.
  final String? frozenReason;

  @override
  Widget build(BuildContext context) {
    final route = switch (entry.type) {
      LedgerType.order => AppRoutes.order,
      LedgerType.errand => AppRoutes.errand,
      LedgerType.settlement || LedgerType.correction => null,
    };
    return AppCard(
      onTap: route == null
          ? null
          : () =>
                Navigator.pushNamed(context, route, arguments: entry.sourceId),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          Text(switch (entry.type) {
            LedgerType.order => 'طلب ${ltr('#${entry.orderNumber}')}',
            LedgerType.errand => entry.title ?? '',
            LedgerType.settlement => 'تسوية أسبوع',
            LedgerType.correction => 'تصحيح في الرصيد',
          }, style: context.text.heading),
          Text(time, style: context.text.caption),
          ...switch (entry.type) {
            LedgerType.settlement => _settlement(context),
            LedgerType.correction => _correction(context),
            LedgerType.order || LedgerType.errand => [
              OrderRow(label: 'مستحقاتك', value: formatPrice(entry.earned)),
              OrderRow(label: 'العمولة', value: formatPrice(entry.commission)),
              OrderRow(label: 'كاش حصّلته', value: formatPrice(entry.cash)),
            ],
          },
          if (frozenReason case final reason?) ...[
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(label: 'متجمّد', tone: ChipTone.warning),
            ),
            if (reason.isNotEmpty)
              Text(
                entry.type == LedgerType.correction
                    ? 'سبب التجميد: $reason'
                    : 'السبب: $reason',
                style: context.text.body,
              ),
          ],
        ],
      ),
    );
  }

  List<Widget> _correction(BuildContext context) => [
    Text(
      entry.amount > 0
          ? 'لصالحك: اتضاف لرصيدك ${formatPrice(entry.amount)}'
          : 'عليك: اتخصم من رصيدك ${formatPrice(-entry.amount)}',
      style: context.text.bodyBold,
    ),
    if (entry.reason case final reason?)
      Text('سبب التصحيح: $reason', style: context.text.body),
  ];

  List<Widget> _settlement(BuildContext context) {
    final week = entry.weekStart!;
    final end = DateTime(week.year, week.month, week.day + 6);
    String date(DateTime day) => ltr('${day.day}/${day.month}/${day.year}');
    return [
      Text('من ${date(week)} لـ ${date(end)}', style: context.text.body),
      Text(switch (entry.amount) {
        > 0 => 'إنت دفعت للشركة ${formatPrice(entry.amount)}',
        < 0 => 'الشركة دفعتلك ${formatPrice(-entry.amount)}',
        _ => 'مكانش في فلوس مستحقة على حد',
      }, style: context.text.bodyBold),
      if (entry.paymentReference case final reference?)
        OrderField(label: 'رقم العملية', value: ltr(reference)),
    ];
  }
}
