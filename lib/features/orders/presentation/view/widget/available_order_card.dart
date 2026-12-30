import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_heading.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:material_ui/material_ui.dart';

class AvailableOrderCard extends StatelessWidget {
  const AvailableOrderCard({
    super.key,
    required this.order,
    required this.from,
    required this.onTap,
  });

  final AvailableOrder order;

  /// Where the driver is, when it is known.
  final GeoPosition? from;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final what = order.title ?? order.description;
    final from = this.from;
    final pickup = order.pickup;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          OrderHeading(type: order.type, number: order.number),
          if (what != null)
            Text(
              what,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.body,
            ),
          const Divider(),
          if (from != null && pickup != null)
            OrderRow(
              label: context.l10n.distanceFromYou,
              value: context.l10n.aboutDistance(
                formatDistance(pickup.metersTo(from)),
              ),
            ),
          if (order.distanceMeters case final meters?)
            OrderRow(label: context.l10n.trip, value: formatDistance(meters)),
          if (order.deliveryFee case final fee?)
            OrderRow(
              label: context.l10n.delivery,
              value: formatPrice(fee),
              isBold: true,
            ),
          if (order.outstandingFee case final owed? when owed > 0)
            OrderRow(
              label: context.l10n.outstandingFee,
              value: formatPrice(owed),
            ),
        ],
      ),
    );
  }
}
