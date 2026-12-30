import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_heading.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_labels.dart';
import 'package:material_ui/material_ui.dart';

/// An order the driver is working on.
class DriverOrderCard extends StatelessWidget {
  const DriverOrderCard({super.key, required this.order, required this.onTap});

  final DriverOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final address = order.deliveryAddress;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          OrderHeading(
            type: order.type,
            number: order.number,
            trailing: StatusChip(
              label: order.status.label(context.l10n),
              tone: order.status.tone,
            ),
          ),
          if (address != null)
            Text(
              context.l10n.deliverToAddress(PlaceTexts.show(address)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.caption,
            ),
        ],
      ),
    );
  }
}
