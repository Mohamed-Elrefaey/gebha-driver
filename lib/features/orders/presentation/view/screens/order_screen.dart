import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/bill_request.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/item_change_sheet.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_action_listener.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_content.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_labels.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_skeletons.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/route_cubit.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/presentation/view/widget/location_card.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// An order the driver accepted, with the buttons for its status.
class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, required this.orderId, this.refuse});

  final String orderId;

  /// For one of Gebha's own drivers, who can give back an order that they have
  /// not started.
  final Widget? refuse;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  void _load() => context.read<OrderCubit>().load(widget.orderId);

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Plans the way again if the stops or the known place changed.
  void _showRoute() {
    final state = context.read<OrderCubit>().state;
    if (state is! SuccessState<OrderView>) return;
    final place = context.read<LocationCubit>().here.value;
    context.read<RouteCubit>().show(state.data.order, place);
  }

  Future<void> _proposeChange(OrderItem item) async {
    final proposal = await askForItemChange(
      context,
      orderId: widget.orderId,
      item: item,
    );
    if (proposal == null || !mounted) return;
    await context.read<OrderActionCubit>().proposeItemChange(proposal);
  }

  void _openBill(int? shopIndex) => Navigator.pushNamed(
    context,
    AppRoutes.orderBill,
    arguments: BillRequest(widget.orderId, shopIndex: shopIndex),
  );

  void _open(String route) =>
      Navigator.pushNamed(context, route, arguments: widget.orderId);

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OrderCubit, BaseState<OrderView>?>(
          listener: (_, _) => _showRoute(),
        ),
        BlocListener<LocationCubit, BaseState<DriverLocation>?>(
          listener: (_, _) => _showRoute(),
        ),
      ],
      child: OrderActionListener(
        child: Scaffold(
          body: SafeArea(
            child: BlocBuilder<OrderCubit, BaseState<OrderView>?>(
              builder: (context, state) => Column(
                children: [
                  ScreenHeader(title: context.l10n.orderDetailsTitle),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: switch (state) {
                        null || LoadingState() => const OrderSkeleton(),
                        ErrorState(:final error) => TabError(
                          message: error,
                          onRetry: _load,
                        ),
                        SuccessState(:final data) => Column(
                          children: [
                            if (data.order.status.isOpen)
                              const LocationCard(hasOpenOrder: true),
                            OrderContent(
                              view: data,
                              onChangeItem: _proposeChange,
                              onBill: _openBill,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _chat(context),
                          ],
                        ),
                      },
                    ),
                  ),
                  if (state case SuccessState(:final data)
                      when data.order.status.isOpen)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: _buttons(context, data.order),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Read only once the order is finished, which the chat screen says.
  Widget _chat(BuildContext context) => AppCard(
    onTap: () => _open(AppRoutes.chat),
    child: Row(
      spacing: AppSpacing.md,
      children: [
        AppIcon(AppIcons.user, color: context.colors.primary),
        Expanded(
          child: Text(context.l10n.customerChat, style: context.text.bodyBold),
        ),
        // Mirrored in RTL.
        Icon(Icons.chevron_right, color: context.colors.inkTertiary),
      ],
    ),
  );

  Widget _buttons(BuildContext context, DriverOrder order) {
    final cubit = context.read<OrderActionCubit>();
    final isLoading = context.watch<OrderActionCubit>().state is LoadingState;
    final change = order.itemChange;

    CustomButton next(String title, OrderStatus status) => CustomButton(
      title: title,
      isLoading: isLoading,
      onTap: order.billAllowsDelivery || status == OrderStatus.preparing
          ? () => cubit.advance(order.id, status)
          : null,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        if (change != null && order.hasPendingChange)
          CustomButton(
            title: context.l10n.withdrawSuggestion,
            kind: ButtonKind.secondary,
            isLoading: isLoading,
            onTap: () => cubit.withdrawItemChange(order.id, change.id),
          ),
        // A bill that was sent is corrected from the card of its shop.
        if (order.canEditBill && (!order.hasOwnCosts || order.nextBill != null))
          CustomButton(
            title: switch (order.nextBill) {
              final index? => context.l10n.enterBillOf(order.shops[index].name),
              null when order.billStatus == null =>
                order.requiresBill
                    ? context.l10n.enterBill
                    : context.l10n.addShopBill,
              null => context.l10n.editBill,
            },
            kind: order.billAllowsDelivery
                ? ButtonKind.secondary
                : ButtonKind.primary,
            onTap: isLoading ? null : () => _openBill(order.nextBill),
          ),
        switch (order.status) {
          OrderStatus.accepted => next(
            order.type.startLabel(context.l10n),
            OrderStatus.preparing,
          ),
          OrderStatus.preparing => next(
            order.type.leaveLabel(context.l10n),
            OrderStatus.onTheWay,
          ),
          OrderStatus.onTheWay => CustomButton(
            title: context.l10n.deliverWithCode,
            onTap: order.billAllowsDelivery
                ? () => _open(AppRoutes.confirmDelivery)
                : null,
          ),
          OrderStatus.delivered ||
          OrderStatus.cancelled => const SizedBox.shrink(),
        },
        if (order.status == OrderStatus.accepted) ?widget.refuse,
      ],
    );
  }
}
