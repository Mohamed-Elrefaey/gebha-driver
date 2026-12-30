import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:material_ui/material_ui.dart';

/// What to buy. [onChange] offers another item to the customer.
class OrderItemsSection extends StatelessWidget {
  const OrderItemsSection({super.key, required this.items, this.onChange});

  final List<OrderItem> items;

  /// Null hides the buttons.
  final ValueChanged<OrderItem>? onChange;

  @override
  Widget build(BuildContext context) {
    return OrderSection(
      title: context.l10n.items,
      children: [
        for (final item in items)
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.name} × ${ltr('${item.quantity}')}',
                      style: context.text.body,
                    ),
                    for (final detail in [
                      if (item.place case final place?) PlaceTexts.show(place),
                      if (item.price case final price?) formatPrice(price),
                      item.note,
                    ].nonNulls)
                      Text(detail, style: context.text.caption),
                  ],
                ),
              ),
              if (onChange case final onChange?)
                CustomButton(
                  title: context.l10n.suggestReplacement,
                  kind: ButtonKind.ghost,
                  width: null,
                  onTap: () => onChange(item),
                ),
            ],
          ),
      ],
    );
  }
}
