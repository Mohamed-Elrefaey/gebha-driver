import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/online_switch.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/received_push_cubit.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/orders_board.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/available_order_card.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/driver_order_card.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_labels.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_skeletons.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/orders_board_cubit.dart';
import 'package:gebha_driver/features/tracking/presentation/view/widget/location_card.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/debt_notice.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/debt_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The first tab. It stays under every other screen, so it is also what tells
/// [LocationCubit] which orders are open.
class OrdersBoardScreen extends StatefulWidget {
  const OrdersBoardScreen({super.key});

  @override
  State<OrdersBoardScreen> createState() => _OrdersBoardScreenState();
}

class _OrdersBoardScreenState extends State<OrdersBoardScreen> {
  late final LocationCubit _location = context.read();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _location.load();
    // The driver may come back from the settings of the phone.
    _lifecycle = AppLifecycleListener(onResume: _location.load);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _location.follow(const {});
    super.dispose();
  }

  Future<void> _refresh() {
    context.read<DebtCubit>().load();
    return Future.wait([
      context.read<OrdersBoardCubit>().refresh(),
      _location.load(),
    ]);
  }

  void _followOpenOrders(BuildContext context, BaseState<OrdersBoard>? state) {
    if (state case SuccessState(:final data)) {
      _location.follow({for (final order in data.mine) order.id});
      _alertNew(context, data.available);
    }
  }

  /// The orders that were on the list already. Null before the first list.
  Set<String>? _known;

  /// A phone without push messages hears of a new order from the list itself.
  void _alertNew(BuildContext context, List<AvailableOrder> orders) {
    final known = _known;
    _known = {...?known, for (final order in orders) order.id};
    if (known == null || !readIsOnline(context)) return;
    final order = orders.where((one) => !known.contains(one.id)).firstOrNull;
    if (order == null) return;
    context.read<ReceivedPushCubit>().add(
      PushMessage(
        title: context.l10n.newOrderTitle,
        body: [
          order.type.title(context.l10n),
          if (order.deliveryFee case final fee?)
            '${context.l10n.delivery} ${formatPrice(fee)}',
        ].join(' · '),
        target: NotificationTarget(
          type: NotificationType.availableOrder,
          orderId: order.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: BlocConsumer<OrdersBoardCubit, BaseState<OrdersBoard>?>(
          listener: _followOpenOrders,
          builder: (context, state) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.xl).add(
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            ),
            children: switch (state) {
              null || LoadingState() => [
                _Title(context.l10n.tabAvailable),
                const OrdersBoardSkeleton(),
              ],
              ErrorState(:final error) => [
                _Title(context.l10n.tabAvailable),
                TabError(
                  message: error,
                  onRetry: context.read<OrdersBoardCubit>().load,
                ),
              ],
              SuccessState(:final data) => _board(context, data),
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _board(BuildContext context, OrdersBoard board) {
    final place = switch (context.watch<LocationCubit>().state) {
      SuccessState(:final data) => data.place,
      _ => null,
    };
    final isOnline = watchIsOnline(context);
    return [
      const DebtNotice(),
      const OnlineSwitch(),
      const SizedBox(height: AppSpacing.md),
      LocationCard(hasOpenOrder: board.mine.isNotEmpty),
      if (board.mine.isNotEmpty) ...[
        _Title(context.l10n.workingOn),
        for (final order in board.mine)
          _Spaced(
            key: ValueKey('mine ${order.id}'),
            child: DriverOrderCard(
              order: order,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.order,
                arguments: order.id,
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
      ],
      _Title(context.l10n.tabAvailable),
      if (!isOnline)
        const OfflineNotice()
      else if (board.available.isEmpty)
        EmptyState(
          icon: AppIcons.box,
          title: context.l10n.ordersEmptyTitle,
          message: context.l10n.ordersEmptyMessage,
        )
      else
        for (final order in sortByNearness(board.available, place))
          _Spaced(
            key: ValueKey(order.id),
            child: AvailableOrderCard(
              order: order,
              from: place,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.availableOrder,
                arguments: order,
              ),
            ),
          ),
    ];
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(text, style: context.text.title),
  );
}

class _Spaced extends StatelessWidget {
  const _Spaced({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: child,
  );
}
