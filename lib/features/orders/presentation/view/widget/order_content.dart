import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/phone_app_buttons.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_route.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_heading.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_items_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_labels.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/pickup_shop_card.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/route_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/saved_photo.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/store_paid_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Everything about an order the driver accepted. The middle sections depend on
/// its type.
class OrderContent extends StatelessWidget {
  const OrderContent({
    super.key,
    required this.view,
    this.onChangeItem,
    this.onBill,
  });

  final OrderView view;
  final ValueChanged<OrderItem>? onChangeItem;

  /// Opens the bill of a shop, by its place in the order.
  final ValueChanged<int>? onBill;

  @override
  Widget build(BuildContext context) {
    final order = view.order;
    final canChange = order.canChangeItems && !order.hasPendingChange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AppCard(
          onTap: null,
          child: OrderHeading(
            type: order.type,
            number: order.number,
            trailing: StatusChip(
              label: order.status.label(context.l10n),
              tone: order.status.tone,
            ),
          ),
        ),
        ?_closed(context, order),
        ?_change(context, order),
        ?_bill(context, order),
        ...switch (order.type) {
          OrderType.buy => [
            if (hasRoute(order)) const RouteSection(),
            if (!_hasShopsInRoute(order)) _shops(context, order),
            OrderItemsSection(
              items: view.items,
              onChange: canChange ? onChangeItem : null,
            ),
          ],
          OrderType.pickup => [
            // Not once a shop asked for money after all.
            if (order.isStorePaid &&
                order.itemsTotal == null &&
                order.status.isOpen)
              StorePaidBanner(
                hasOutstandingFee: (order.outstandingFee ?? 0) > 0,
              ),
            if (hasRoute(order)) const RouteSection(),
            if (!_hasShopsInRoute(order)) _shops(context, order),
            if (order.hasOwnCosts)
              for (final (index, shop) in order.shops.indexed)
                PickupShopCard(
                  shop: shop,
                  onBill: order.canEditBill && onBill != null
                      ? () => onBill!(index)
                      : null,
                ),
            if (order.pickupPhoto case final path? when !order.hasOwnCosts)
              OrderSection(
                title: context.l10n.photoFromCustomer,
                children: [
                  SavedPhoto(title: context.l10n.customerPhoto, path: path),
                ],
              ),
          ],
          OrderType.send => [
            OrderSection(
              title: context.l10n.pickUpAt,
              children: [
                // The customer hands the parcel over themselves.
                if (order.customerName case final name?)
                  Text(name, style: context.text.bodyBold),
                if (order.pickupAddress case final address?)
                  Text(PlaceTexts.show(address), style: context.text.body),
                ..._customerPhone(context, order),
                if (order.pickup case final place? when order.status.isOpen)
                  DirectionsButton(
                    title: context.l10n.directionsToPickup,
                    place: place,
                  ),
              ],
            ),
          ],
          OrderType.errand => const <Widget>[],
        },
        if (order.description case final description? when !order.hasOwnCosts)
          OrderSection(
            title: order.type == OrderType.send
                ? context.l10n.parcel
                : context.l10n.details,
            children: [Text(description, style: context.text.body)],
          ),
        if (order.note case final note?)
          OrderSection(
            title: context.l10n.customerNote,
            children: [Text(note, style: context.text.body)],
          ),
        _delivery(context, order),
        _money(context, order),
      ],
    );
  }

  /// Until the driver has everything, the route shows the shops.
  static bool _hasShopsInRoute(DriverOrder order) =>
      hasRoute(order) && order.status != OrderStatus.onTheWay;

  /// A pickup from one shop has it in the order itself.
  Widget _shops(BuildContext context, DriverOrder order) =>
      order.shops.isEmpty && order.type == OrderType.pickup
      ? OrderSection(
          title: context.l10n.shop,
          children: [
            Text(
              order.storeName ?? order.title ?? '',
              style: context.text.bodyBold,
            ),
            if (order.pickupAddress case final address?)
              Text(PlaceTexts.show(address), style: context.text.body),
            if (order.storeOrderNumber case final number?)
              OrderRow(
                label: context.l10n.storeOrderNumber,
                value: ltr(number),
              ),
          ],
        )
      : OrderSection(
          title: context.l10n.shopsInOrder,
          children: [
            for (final shop in order.shops) ...[
              OrderField(
                label: shop.name,
                value: PlaceTexts.show(shop.address),
              ),
              if (shop.orderNumber case final number?)
                OrderRow(
                  label: context.l10n.storeOrderNumber,
                  value: ltr(number),
                ),
            ],
          ],
        );

  Widget? _closed(BuildContext context, DriverOrder order) =>
      switch (order.status) {
        OrderStatus.cancelled => AppBanner(
          title: context.l10n.orderCancelledTitle,
          message: context.l10n.orderCancelledMessage,
          tone: BannerTone.danger,
        ),
        OrderStatus.delivered => AppBanner(
          title: context.l10n.orderDeliveredTitle,
          message: context.l10n.orderDeliveredMessage,
          tone: BannerTone.success,
        ),
        _ => null,
      };

  Widget? _change(BuildContext context, DriverOrder order) {
    final change = order.itemChange;
    if (change == null || order.status != OrderStatus.preparing) return null;
    final swap = context.l10n.itemSwap(change.name, change.oldName);
    return switch (change.status) {
      ItemChangeStatus.pending => AppBanner(
        title: context.l10n.changePendingTitle,
        message: context.l10n.changePendingMessage(swap),
        tone: BannerTone.warning,
      ),
      ItemChangeStatus.approved => AppBanner(
        title: context.l10n.changeApprovedTitle,
        message: context.l10n.changeApprovedMessage(swap),
        tone: BannerTone.success,
      ),
      ItemChangeStatus.refused => AppBanner(
        title: context.l10n.changeRefusedTitle,
        message: context.l10n.changeRefusedMessage(swap),
        tone: BannerTone.danger,
      ),
    };
  }

  Widget? _bill(BuildContext context, DriverOrder order) => !order.status.isOpen
      ? null
      : switch (order.billStatus) {
          null => null,
          BillStatus.partial => AppBanner(
            title: context.l10n.billPartialTitle,
            message: context.l10n.billPartialMessage,
            tone: BannerTone.warning,
          ),
          BillStatus.open => AppBanner(
            title: context.l10n.billReceived,
            message: context.l10n.billOpenMessage,
          ),
          BillStatus.overBudget => AppBanner(
            title: context.l10n.billOverBudgetTitle,
            message: context.l10n.billOverBudgetMessage,
            tone: BannerTone.warning,
          ),
          BillStatus.approved => AppBanner(
            title: context.l10n.billApprovedTitle,
            message: context.l10n.billApprovedMessage,
            tone: BannerTone.success,
          ),
          BillStatus.objected => AppBanner(
            title: context.l10n.billObjectedTitle,
            message: [
              ?order.billObjection,
              context.l10n.billObjectedMessage,
            ].join('\n'),
            tone: BannerTone.danger,
          ),
        };

  List<Widget> _customerPhone(BuildContext context, DriverOrder order) => [
    if (order.customerPhone case final phone? when order.status.isOpen) ...[
      SelectableText(EgyptianPhone.toDisplay(phone), style: context.text.body),
      CallButton(title: context.l10n.callCustomer, phone: phone),
    ],
  ];

  Widget _delivery(BuildContext context, DriverOrder order) => OrderSection(
    title: context.l10n.deliverTo,
    children: [
      if (order.type == OrderType.send
              ? order.recipientName
              : order.customerName
          case final name?)
        Text(name, style: context.text.bodyBold),
      if (order.recipientPhone case final phone?)
        SelectableText(
          EgyptianPhone.toDisplay(phone),
          style: context.text.body,
        ),
      if (order.deliveryAddress case final address?)
        Text(PlaceTexts.show(address), style: context.text.body),
      if (order.type != OrderType.send)
        ..._customerPhone(context, order)
      else if (order.recipientPhone case final phone? when order.status.isOpen)
        CallButton(title: context.l10n.callRecipient, phone: phone),
      // The route has the customer's own button.
      if (order.delivery case final place?
          when order.status.isOpen && !hasRoute(order))
        DirectionsButton(
          title: context.l10n.directionsToRecipient,
          place: place,
        ),
    ],
  );

  Widget _money(BuildContext context, DriverOrder order) => OrderSection(
    title: context.l10n.money,
    children: [
      for (final (label, amount) in [
        (context.l10n.customerBudget, order.budget),
        (context.l10n.itemsPrice, order.itemsTotal),
        (context.l10n.delivery, order.deliveryFee),
        // Hidden while the service is free.
        (
          context.l10n.serviceFee,
          order.serviceFee == 0 ? null : order.serviceFee,
        ),
      ])
        if (amount != null) OrderRow(label: label, value: formatPrice(amount)),
      if (order.outstandingFee case final owed? when owed > 0) ...[
        OrderRow(label: context.l10n.outstandingFee, value: formatPrice(owed)),
        if (order.status.isOpen)
          Text(context.l10n.outstandingFeeNote, style: context.text.caption),
      ],
      if (order.discount case final discount? when discount > 0) ...[
        OrderRow(
          label: context.l10n.customerDiscount,
          value: '- ${formatPrice(discount)}',
        ),
        Text(context.l10n.customerDiscountNote, style: context.text.caption),
      ],
      if (order.total case final total?)
        OrderRow(
          label: context.l10n.collectFromCustomer,
          value: formatPrice(total),
          isBold: true,
        )
      else
        Text(context.l10n.totalNotSet, style: context.text.caption),
    ],
  );
}
