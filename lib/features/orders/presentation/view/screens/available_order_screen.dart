import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_route.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_action_listener.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_heading.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_skeletons.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/store_paid_banner.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/available_order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The summary of an order, with the button to accept it.
class AvailableOrderScreen extends StatefulWidget {
  const AvailableOrderScreen({super.key, required this.orderId, this.order});

  final String orderId;

  /// As it was in the list. Null when a notification opened the screen.
  final AvailableOrder? order;

  @override
  State<AvailableOrderScreen> createState() => _AvailableOrderScreenState();
}

class _AvailableOrderScreenState extends State<AvailableOrderScreen> {
  /// The last known one, which stays on the screen when it is not available any
  /// more.
  late AvailableOrder? _order = widget.order;

  void _load() => context.read<AvailableOrderCubit>().load(widget.orderId);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final action = context.watch<OrderActionCubit>().state;
    final state = context.watch<AvailableOrderCubit>().state;
    final isMissing = switch (state) {
      SuccessState(data: null) => true,
      _ => false,
    };
    if (state case SuccessState(:final data?)) _order = data;
    final order = _order;
    // Accepting it takes it off the list too, a moment before the answer.
    final isGone =
        isMissing && action is! LoadingState && action is! SuccessState;
    return OrderActionListener(
      onDone: (_) => Navigator.pushReplacementNamed(
        context,
        AppRoutes.order,
        arguments: widget.orderId,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: context.l10n.availableOrderTitle),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: switch (state) {
                    _ when order != null => _summary(context, order),
                    ErrorState(:final error) => TabError(
                      message: error,
                      onRetry: _load,
                    ),
                    SuccessState() => null,
                    _ => const OrderSkeleton(),
                  },
                ),
              ),
              if (order != null || isGone)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: isGone
                      ? AppBanner(
                          title: context.l10n.requestUnavailableTitle,
                          message: context.l10n.orderGoneMessage,
                          tone: BannerTone.warning,
                        )
                      : CustomButton(
                          title: context.l10n.acceptOrder,
                          isLoading: action is LoadingState,
                          onTap: () => context.read<OrderActionCubit>().accept(
                            widget.orderId,
                            seenEditedAt: order?.editedAt,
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
            title: context.l10n.buyFrom,
            children: [
              for (final shop in order.shops)
                OrderField(
                  label: shop.name,
                  value: PlaceTexts.show(shop.address),
                ),
              if (order.itemCount case final count?)
                OrderRow(label: context.l10n.itemCount, value: '$count'),
              if (order.budget case final budget?)
                OrderRow(
                  label: context.l10n.customerBudget,
                  value: formatPrice(budget),
                ),
            ],
          ),
        ],
        OrderType.pickup => [
          if (order.isStorePaid) const StorePaidBanner(),
          OrderSection(
            title: context.l10n.pickUpFrom,
            children: [
              if (order.shops.isEmpty) ...[
                if (order.title case final store?)
                  Text(store, style: context.text.bodyBold),
                if (order.pickupAddress case final address?)
                  Text(PlaceTexts.show(address), style: context.text.body),
              ] else
                for (final shop in order.shops)
                  OrderField(
                    label: shop.name,
                    value: PlaceTexts.show(shop.address),
                  ),
              if (!order.isStorePaid)
                OrderRow(
                  label: context.l10n.storeOrderPrice,
                  value: switch (order.itemsTotal) {
                    final amount? => formatPrice(amount),
                    null => context.l10n.unknown,
                  },
                ),
            ],
          ),
        ],
        OrderType.send || OrderType.errand => [
          if (order.description case final description?)
            OrderSection(
              title: context.l10n.youWillDeliver,
              children: [Text(description, style: context.text.body)],
            ),
        ],
      },
      OrderSection(
        title: context.l10n.trip,
        children: [
          if (order.shops.length > 1) ...[
            OrderRow(
              label: context.l10n.shopCount,
              value: '${order.shops.length}',
            ),
            if (metersThroughShops(
                  order.shops,
                  context.watch<LocationCubit>().here.value,
                )
                case final meters?)
              OrderRow(
                label: context.l10n.shopsDistance,
                value: context.l10n.aboutDistance(formatDistance(meters)),
              ),
          ],
          if (order.distanceMeters case final meters?)
            OrderRow(
              label: context.l10n.distance,
              value: formatDistance(meters),
            ),
          if (order.deliveryFee case final fee?)
            OrderRow(
              label: context.l10n.delivery,
              value: formatPrice(fee),
              isBold: true,
            ),
          if (order.outstandingFee case final owed? when owed > 0) ...[
            OrderRow(
              label: context.l10n.outstandingFee,
              value: formatPrice(owed),
            ),
            Text(context.l10n.outstandingFeeNote, style: context.text.caption),
          ],
        ],
      ),
      Text(
        context.l10n.customerHiddenUntilAccepted,
        style: context.text.caption,
      ),
    ],
  );
}
