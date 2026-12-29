import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_heading.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_items_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_labels.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/saved_photo.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/store_paid_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Everything about an order the driver accepted. The middle sections depend on
/// its type.
class OrderContent extends StatelessWidget {
  const OrderContent({super.key, required this.view, this.onChangeItem});

  final OrderView view;
  final ValueChanged<OrderItem>? onChangeItem;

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
              label: order.status.label,
              tone: order.status.tone,
            ),
          ),
        ),
        ?_closed(order),
        ?_change(order),
        ?_bill(order),
        ...switch (order.type) {
          OrderType.buy => [
            OrderSection(
              title: 'المحلات بالترتيب',
              children: [
                for (final shop in order.shops)
                  OrderField(label: shop.name, value: shop.address),
              ],
            ),
            OrderItemsSection(
              items: view.items,
              onChange: canChange ? onChangeItem : null,
            ),
          ],
          OrderType.pickup => [
            if (order.isStorePaid && order.status.isOpen)
              StorePaidBanner(
                hasOutstandingFee: (order.outstandingFee ?? 0) > 0,
              ),
            OrderSection(
              title: 'المحل',
              children: [
                Text(
                  order.storeName ?? order.title ?? '',
                  style: context.text.bodyBold,
                ),
                if (order.pickupAddress case final address?)
                  Text(address, style: context.text.body),
                if (order.storeOrderNumber case final number?)
                  OrderRow(label: 'رقم الأوردر عندهم', value: ltr(number)),
              ],
            ),
            if (order.pickupPhoto case final path?)
              OrderSection(
                title: 'صورة من العميل',
                children: [SavedPhoto(title: 'صورة العميل', path: path)],
              ),
          ],
          OrderType.send => [
            if (order.pickupAddress case final address?)
              OrderSection(
                title: 'الاستلام من',
                children: [Text(address, style: context.text.body)],
              ),
          ],
          OrderType.errand => const <Widget>[],
        },
        if (order.description case final description?)
          OrderSection(
            title: order.type == OrderType.send ? 'الحاجة' : 'تفاصيل',
            children: [Text(description, style: context.text.body)],
          ),
        if (order.note case final note?)
          OrderSection(
            title: 'ملاحظة العميل',
            children: [Text(note, style: context.text.body)],
          ),
        _delivery(context, order),
        _money(context, order),
      ],
    );
  }

  Widget? _closed(DriverOrder order) => switch (order.status) {
    OrderStatus.cancelled => const AppBanner(
      title: 'الطلب اتلغى',
      message: 'ماتكمّلش فيه. لو الحاجة معاك كلّم الدعم.',
      tone: BannerTone.danger,
    ),
    OrderStatus.delivered => const AppBanner(
      title: 'الطلب اتسلّم',
      message: 'خلصت الطلب ده، وتقدر تقبل غيره.',
      tone: BannerTone.success,
    ),
    _ => null,
  };

  Widget? _change(DriverOrder order) {
    final change = order.itemChange;
    if (change == null || order.status != OrderStatus.preparing) return null;
    final swap = '«${change.name}» بدل «${change.oldName}»';
    return switch (change.status) {
      ItemChangeStatus.pending => AppBanner(
        title: 'مستنيين رد العميل',
        message: 'اقترحت $swap. ماتشتريش البديل قبل ما يوافق.',
        tone: BannerTone.warning,
      ),
      ItemChangeStatus.approved => AppBanner(
        title: 'العميل وافق على البديل',
        message: 'هات $swap.',
        tone: BannerTone.success,
      ),
      ItemChangeStatus.refused => AppBanner(
        title: 'الاقتراح مااتقبلش',
        message: 'ماتجيبش $swap.',
        tone: BannerTone.danger,
      ),
    };
  }

  Widget? _bill(DriverOrder order) => !order.status.isOpen
      ? null
      : switch (order.billStatus) {
          null => null,
          BillStatus.open => const AppBanner(
            title: 'الحساب وصل للعميل',
            message: 'تقدر تكمّل. لو اعترض هنقولك هنا.',
          ),
          BillStatus.overBudget => const AppBanner(
            title: 'الحساب زاد عن الميزانية',
            message: 'الطلب واقف لحد ما العميل يوافق.',
            tone: BannerTone.warning,
          ),
          BillStatus.approved => const AppBanner(
            title: 'العميل وافق على الحساب',
            message: 'الحساب ده نهائي.',
            tone: BannerTone.success,
          ),
          BillStatus.objected => AppBanner(
            title: 'العميل اعترض على الحساب',
            message: [
              ?order.billObjection,
              'عدّل الحساب، أو استنى لما يوافق عليه.',
            ].join('\n'),
            tone: BannerTone.danger,
          ),
        };

  Widget _delivery(BuildContext context, DriverOrder order) => OrderSection(
    title: 'التوصيل إلى',
    children: [
      if (order.recipientName ?? order.customerName case final name?)
        Text(name, style: context.text.bodyBold),
      if (order.recipientPhone case final phone?)
        SelectableText(
          EgyptianPhone.toDisplay(phone),
          style: context.text.body,
        ),
      if (order.deliveryAddress case final address?)
        Text(address, style: context.text.body),
    ],
  );

  Widget _money(BuildContext context, DriverOrder order) => OrderSection(
    title: 'الفلوس',
    children: [
      for (final (label, amount) in [
        ('ميزانية العميل', order.budget),
        ('تمن الحاجات', order.itemsTotal),
        ('التوصيل', order.deliveryFee),
        // Hidden while the service is free.
        ('رسوم الخدمة', order.serviceFee == 0 ? null : order.serviceFee),
      ])
        if (amount != null) OrderRow(label: label, value: formatPrice(amount)),
      if (order.outstandingFee case final owed? when owed > 0) ...[
        OrderRow(label: 'رسم إلغاء قديم (للشركة)', value: formatPrice(owed)),
        if (order.status.isOpen)
          Text(
            'حصّله من العميل مع الحساب، وهو من حق الشركة مش ليك.',
            style: context.text.caption,
          ),
      ],
      if (order.discount case final discount? when discount > 0) ...[
        OrderRow(label: 'خصم للعميل', value: '- ${formatPrice(discount)}'),
        Text(
          'الخصم على الشركة مش عليك، وبيتحسبلك في محفظتك.',
          style: context.text.caption,
        ),
      ],
      if (order.total case final total?)
        OrderRow(
          label: 'تحصّل من العميل',
          value: formatPrice(total),
          isBold: true,
        )
      else
        Text('الإجمالي لسه ما اتحددش', style: context.text.caption),
    ],
  );
}
