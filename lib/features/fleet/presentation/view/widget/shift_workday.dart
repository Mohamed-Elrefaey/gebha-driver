import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_card.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_sheets.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_tasks_banner.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/add_shift_task_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_money_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_orders_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_tasks_cubit.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/driver_order_card.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/presentation/view/widget/location_card.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// What a shift after its pickup has: the orders, the money and the emergency.
class ShiftWorkday extends StatefulWidget {
  const ShiftWorkday({super.key, required this.shift});

  final Shift shift;

  @override
  State<ShiftWorkday> createState() => _ShiftWorkdayState();
}

class _ShiftWorkdayState extends State<ShiftWorkday> {
  late final LocationCubit _location;

  @override
  void initState() {
    super.initState();
    _location = context.read<LocationCubit>()..load();
    final orders = context.read<ShiftOrdersCubit>();
    if (orders.state == null) orders.load();
    _follow(orders.state);
    context.read<ShiftMoneyCubit>().load();
  }

  /// The customers of the open orders see where the driver is.
  void _follow(BaseState<List<DriverOrder>>? state) {
    if (state case SuccessState(:final data)) {
      _location.follow({
        for (final order in data)
          if (order.status.isOpen) order.id,
      });
    }
  }

  @override
  void dispose() {
    _location.follow(const {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShiftOrdersCubit, BaseState<List<DriverOrder>>?>(
      listener: (context, state) {
        _follow(state);
        // A delivered order changes the sums.
        context.read<ShiftMoneyCubit>().load();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          const ShiftTasksBanner(),
          if (widget.shift.status == ShiftStatus.active) const _Location(),
          if (widget.shift.status != ShiftStatus.settling) const _Orders(),
          const _Money(),
          if (widget.shift.status != ShiftStatus.settling)
            _Emergency(widget.shift),
        ],
      ),
    );
  }
}

class _Location extends StatelessWidget {
  const _Location();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LocationCubit, BaseState<DriverLocation>?>(
        builder: (context, state) {
          final orders = context.watch<ShiftOrdersCubit>().state;
          return LocationCard(
            hasOpenOrder:
                orders is SuccessState<List<DriverOrder>> &&
                orders.data.any((order) => order.status.isOpen),
          );
        },
      );
}

class _Orders extends StatelessWidget {
  const _Orders();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ShiftOrdersCubit, BaseState<List<DriverOrder>>?>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.fleetOrders, style: context.text.heading),
          ...switch (state) {
            null || LoadingState() => const [
              Skeleton(child: SkeletonBox(height: AppSizes.control)),
            ],
            ErrorState(:final error) => [
              InlineError(
                message: error,
                onRetry: context.read<ShiftOrdersCubit>().load,
              ),
            ],
            SuccessState(:final data) => _list(context, data),
          },
        ],
      ),
    );
  }

  List<Widget> _list(BuildContext context, List<DriverOrder> orders) {
    final delivered = orders
        .where((order) => order.status == OrderStatus.delivered)
        .length;
    return [
      if (!orders.any((order) => order.status.isOpen))
        Text(context.l10n.fleetNoOpenOrder, style: context.text.caption),
      for (final order in orders)
        if (order.status.isOpen)
          DriverOrderCard(
            order: order,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.order,
              arguments: order.id,
            ),
          ),
      if (delivered > 0)
        Text(
          context.l10n.fleetDeliveredCount(delivered),
          style: context.text.captionBold,
        ),
    ];
  }
}

class _Money extends StatelessWidget {
  const _Money();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ShiftMoneyCubit, BaseState<ShiftMoney>?>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (state case SuccessState(:final data))
            CashLimitBanner(data.cashState),
          ShiftCard(
            icon: Icons.payments_outlined,
            title: l10n.moneyTitle,
            details: [
              if (state case SuccessState(:final data))
                (l10n.moneyExpectedCash, formatPrice(data.expectedCash)),
            ],
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.shiftMoney);
              if (context.mounted) await context.read<ShiftMoneyCubit>().load();
            },
            child: switch (state) {
              null || LoadingState() => const Skeleton(
                child: SkeletonBox(height: AppSpacing.lg),
              ),
              // The card opens the screen, which has the button to try again.
              ErrorState(:final error) => Text(
                error,
                style: context.text.caption,
              ),
              SuccessState() => null,
            },
          ),
        ],
      ),
    );
  }
}

/// Shows only near the limit of cash, or at it.
class CashLimitBanner extends StatelessWidget {
  const CashLimitBanner(this.state, {super.key});

  final CashState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (state) {
      CashState.ok => const SizedBox.shrink(),
      CashState.near => AppBanner(
        tone: BannerTone.warning,
        title: l10n.cashNearTitle,
        message: l10n.cashNearMessage,
      ),
      CashState.full => AppBanner(
        tone: BannerTone.danger,
        title: l10n.cashFullTitle,
        message: l10n.cashFullMessage,
      ),
    };
  }
}

class _Emergency extends StatelessWidget {
  const _Emergency(this.shift);

  final Shift shift;

  Future<void> _report(BuildContext context) async {
    final report = await askForEmergency(context);
    if (report == null || !context.mounted) return;
    final location = context.read<LocationCubit>();
    final add = context.read<AddShiftTaskCubit>();
    // The newest place, or none, and then the server takes the last it knows.
    await location.load();
    final (kind, note) = report;
    await add.add(
      ShiftTask(
        kind: TaskKind.emergency,
        emergency: kind,
        note: note,
        location: location.here.value,
      ),
    );
    if (!context.mounted) return;
    AppToast.show(context, context.l10n.emergencySaved);
    await context.read<ShiftTasksCubit>().send();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (shift.hasEmergency) {
      return AppBanner(
        tone: BannerTone.warning,
        title: l10n.emergencyOpenTitle,
        message: l10n.emergencyOpenMessage,
      );
    }
    final state = context.watch<ShiftTasksCubit>().state;
    final isWaiting =
        state is SuccessState<TaskQueue> && state.data.has(TaskKind.emergency);
    if (isWaiting) {
      return AppBanner(
        tone: BannerTone.danger,
        title: l10n.emergencyWaitingTitle,
        message: l10n.emergencyWaitingMessage,
      );
    }
    return AppCard(
      onTap: () => _report(context),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.warning_amber_rounded,
              color: context.colors.danger,
            ),
          ),
          Expanded(
            child: Text(
              l10n.emergencyReport,
              style: context.text.bodyBold.copyWith(
                color: context.colors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
