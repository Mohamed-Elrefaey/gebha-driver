import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/saved_photo.dart';
import 'package:material_ui/material_ui.dart';

/// What to take from one shop of a pickup order, and what to pay there.
class PickupShopCard extends StatelessWidget {
  const PickupShopCard({super.key, required this.shop, this.onBill});

  final OrderShop shop;

  /// Null when there is no bill to send or to correct.
  final VoidCallback? onBill;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itemsTotal = shop.itemsTotal;
    return OrderSection(
      title: shop.name,
      children: [
        if (shop.description case final description?)
          Text(description, style: context.text.body),
        if (shop.cost == ShopCost.paid && itemsTotal == null)
          Text(l10n.storePaidTitle, style: context.text.captionBold)
        else
          OrderRow(
            label: shop.cost == ShopCost.known && shop.billPhoto == null
                ? l10n.payShop
                : l10n.itemsPrice,
            value: itemsTotal == null
                ? l10n.costNotKnown
                : formatPrice(itemsTotal),
            isBold: true,
          ),
        if (shop.photo case final path?)
          SavedPhoto(title: l10n.customerPhoto, path: path),
        if (onBill case final onBill?)
          CustomButton(
            title: shop.billPhoto != null
                ? l10n.editBill
                : shop.needsBill
                ? l10n.billPhotoTake
                : l10n.addShopBill,
            kind: ButtonKind.secondary,
            onTap: onBill,
          ),
      ],
    );
  }
}
