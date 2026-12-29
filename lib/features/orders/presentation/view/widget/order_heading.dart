import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/icon_tile.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_labels.dart';
import 'package:material_ui/material_ui.dart';

/// The icon, kind and number of an order, with [trailing] under them.
class OrderHeading extends StatelessWidget {
  const OrderHeading({
    super.key,
    required this.type,
    required this.number,
    this.trailing,
  });

  final OrderType type;
  final int number;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        IconTile(
          icon: type.icon,
          size: AppSizes.iconTile,
          background: context.colors.primarySoft,
          foreground: context.colors.primary,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(type.title(context.l10n), style: context.text.bodyBold),
              Text(ltr('#$number'), style: context.text.caption),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
