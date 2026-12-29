import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:material_ui/material_ui.dart';

/// One entry, which opens its order or errand.
class LedgerEntryCard extends StatelessWidget {
  const LedgerEntryCard({super.key, required this.entry, required this.time});

  final LedgerEntry entry;

  /// When it happened, as the list around it needs it.
  final String time;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.pushNamed(context, switch (entry.type) {
        LedgerType.order => AppRoutes.order,
        LedgerType.errand => AppRoutes.errand,
      }, arguments: entry.sourceId),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          Text(switch (entry.type) {
            LedgerType.order => 'طلب ${ltr('#${entry.orderNumber}')}',
            LedgerType.errand => entry.title ?? '',
          }, style: context.text.heading),
          Text(time, style: context.text.caption),
          OrderRow(label: 'مستحقاتك', value: formatPrice(entry.earned)),
          OrderRow(label: 'العمولة', value: formatPrice(entry.commission)),
          OrderRow(label: 'كاش حصّلته', value: formatPrice(entry.cash)),
        ],
      ),
    );
  }
}
