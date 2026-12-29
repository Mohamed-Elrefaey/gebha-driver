import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/orders_board.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/available_order_card.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/driver_order_card.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_skeletons.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/orders_board_cubit.dart';
import 'package:gebha_driver/features/tracking/presentation/view/widget/location_card.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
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

  Future<void> _refresh() => Future.wait([
    context.read<OrdersBoardCubit>().refresh(),
    _location.load(),
  ]);

  void _followOpenOrders(BuildContext context, BaseState<OrdersBoard>? state) {
    if (state case SuccessState(:final data)) {
      _location.follow({for (final order in data.mine) order.id});
    }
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
    return [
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
      if (board.available.isEmpty)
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
