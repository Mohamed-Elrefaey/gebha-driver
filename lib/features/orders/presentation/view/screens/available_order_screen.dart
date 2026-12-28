import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_action_listener.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_heading.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/store_paid_banner.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/available_order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The summary of an order, with the button to accept it.
class AvailableOrderScreen extends StatefulWidget {
  const AvailableOrderScreen({super.key, required this.order});

  /// As it was in the list.
  final AvailableOrder order;

  @override
  State<AvailableOrderScreen> createState() => _AvailableOrderScreenState();
}

class _AvailableOrderScreenState extends State<AvailableOrderScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AvailableOrderCubit>().load(widget.order.id);
  }

  @override
  Widget build(BuildContext context) {
    final action = context.watch<OrderActionCubit>().state;
    final isMissing = switch (context.watch<AvailableOrderCubit>().state) {
      SuccessState(data: null) => true,
      _ => false,
    };
    // Accepting it takes it off the list too, a moment before the answer.
    final isGone =
        isMissing && action is! LoadingState && action is! SuccessState;
    return OrderActionListener(
      onDone: (_) => Navigator.pushReplacementNamed(
        context,
        AppRoutes.order,
        arguments: widget.order.id,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'طلب متاح'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: _summary(context, widget.order),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: isGone
                    ? const AppBanner(
                        title: 'الطلب ده مبقاش متاح',
                        message: 'سواق تاني قبله، أو العميل لغاه.',
                        tone: BannerTone.warning,
                      )
                    : CustomButton(
                        title: 'اقبل الطلب',
                        isLoading: action is LoadingState,
                        onTap: () => context.read<OrderActionCubit>().accept(
                          widget.order.id,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(BuildContext context, AvailableOrder order) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      AppCard(
        onTap: null,
        child: OrderHeading(type: order.type, number: order.number),
      ),
      ...switch (order.type) {
        OrderType.buy => [
          OrderSection(
            title: 'هتشتري من',
            children: [
              for (final shop in order.shops)
                OrderField(label: shop.name, value: shop.address),
              if (order.itemCount case final count?)
                OrderRow(label: 'عدد الأصناف', value: '$count'),
              if (order.budget case final budget?)
                OrderRow(label: 'ميزانية العميل', value: formatPrice(budget)),
            ],
          ),
        ],
        OrderType.pickup => [
          if (order.isStorePaid) const StorePaidBanner(),
          OrderSection(
            title: 'هتستلم من',
            children: [
              if (order.title case final store?)
                Text(store, style: context.text.bodyBold),
              if (order.pickupAddress case final address?)
                Text(address, style: context.text.body),
              if (!order.isStorePaid)
                OrderRow(
                  label: 'تمن الأوردر',
                  value: switch (order.itemsTotal) {
                    final amount? => formatPrice(amount),
                    null => 'مش معروف',
                  },
                ),
            ],
          ),
        ],
        OrderType.send || OrderType.errand => [
          if (order.description case final description?)
            OrderSection(
              title: 'هتوصّل',
              children: [Text(description, style: context.text.body)],
            ),
        ],
      },
      OrderSection(
        title: 'المشوار',
        children: [
          if (order.distanceMeters case final meters?)
            OrderRow(label: 'المسافة', value: formatDistance(meters)),
          if (order.deliveryFee case final fee?)
            OrderRow(label: 'التوصيل', value: formatPrice(fee), isBold: true),
        ],
      ),
      Text(
        'اسم العميل والعنوان بالتفصيل هيظهروا بعد ما تقبل الطلب.',
        style: context.text.caption,
      ),
    ],
  );
}
