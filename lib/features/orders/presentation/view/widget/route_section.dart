import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/phone_app_buttons.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_route.dart';
import 'package:gebha_driver/features/orders/presentation/view/map/route_map.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/stop_badge.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/route_cubit.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Where the driver goes for the order: the map, then the stops in the order of
/// the shortest way, with the next one highlighted.
class RouteSection extends StatelessWidget {
  const RouteSection({super.key});

  Future<void> _refresh(BuildContext context) async {
    final location = context.read<LocationCubit>();
    final cubit = context.read<RouteCubit>();
    await location.load();
    if (!context.mounted) return;
    cubit.refresh(location.here.value);
    AppToast.show(
      context,
      location.here.value == null
          ? context.l10n.routeRefreshedNoPlace
          : context.l10n.routeRefreshed,
    );
  }

  void _mark(BuildContext context, RouteStop stop, bool isVisited) =>
      context.read<RouteCubit>().mark(
        stop,
        isVisited: isVisited,
        from: context.read<LocationCubit>().here.value,
      );

  @override
  Widget build(BuildContext context) {
    final route = switch (context.watch<RouteCubit>().state) {
      SuccessState(:final data) => data,
      _ => null,
    };
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.routeTitle,
                  style: context.text.heading,
                ),
              ),
              IconButton(
                tooltip: context.l10n.refreshRoute,
                color: context.colors.primary,
                onPressed: () => _refresh(context),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (route == null)
            const Skeleton(child: SkeletonBox(height: AppSizes.map))
          else
            ..._route(context, route),
        ],
      ),
    );
  }

  List<Widget> _route(BuildContext context, OrderRoute route) {
    final map = serviceLocator<RouteMap>();
    final done = route.visited.length;
    final markers = [
      for (final (index, stop) in route.left.indexed)
        if (stop.position case final place?)
          RouteMarker(
            place: place,
            number: stop.isShop ? done + index + 1 : null,
          ),
    ];
    final places = route.placesLeft;
    return [
      if (map.isAvailable && markers.isNotEmpty) ...[
        SizedBox(
          height: AppSizes.map,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: map.build(
              stops: markers,
              driver: context.read<LocationCubit>().here,
            ),
          ),
        ),
        Text(context.l10n.routeLineNote, style: context.text.caption),
      ],
      if (route.left.length > 1)
        if (route.totalMeters case final meters?)
          Text(
            context.l10n.routeTotal(formatDistance(meters)),
            style: context.text.body,
          ),
      for (final (index, stop) in route.visited.indexed)
        _StopTile(
          stop: stop,
          number: index + 1,
          shopCount: route.shopCount,
          isVisited: true,
          onMark: () => _mark(context, stop, false),
        ),
      for (final (index, stop) in route.left.indexed)
        _StopTile(
          stop: stop,
          number: done + index + 1,
          shopCount: route.shopCount,
          isNext: index == 0,
          distance: switch (route.metersTo(index)) {
            final meters? when index == 0 && route.from != null =>
              context.l10n.stopFromYou(formatDistance(meters)),
            final meters? => context.l10n.stopFromLast(formatDistance(meters)),
            null => null,
          },
          onMark: stop.isShop ? () => _mark(context, stop, true) : null,
        ),
      if (places.length > 1) RouteButton(stops: places),
    ];
  }
}

class _StopTile extends StatelessWidget {
  const _StopTile({
    required this.stop,
    required this.number,
    required this.shopCount,
    this.isNext = false,
    this.isVisited = false,
    this.distance,
    this.onMark,
  });

  final RouteStop stop;
  final int number;

  /// The shops of the whole order.
  final int shopCount;
  final bool isNext;
  final bool isVisited;
  final String? distance;

  /// Null for the customer.
  final VoidCallback? onMark;

  String _label(AppLocalizations l10n) => switch (stop) {
    RouteStop(isShop: false) => l10n.customerHome,
    _ when shopCount == 1 => l10n.shop,
    _ => l10n.shopOrdinal('$number'),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final place = stop.position;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isNext ? colors.primarySoft : colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: isNext ? colors.primary : colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              StopBadge(
                number: stop.isShop ? number : null,
                isNext: isNext,
                isVisited: isVisited,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _label(context.l10n),
                          style: context.text.captionBold,
                        ),
                        if (isNext)
                          StatusChip(
                            label: context.l10n.nextStop,
                            tone: ChipTone.brand,
                          ),
                        if (isVisited)
                          StatusChip(
                            label: context.l10n.stopVisited,
                            tone: ChipTone.success,
                          ),
                      ],
                    ),
                    if (stop.name case final name?)
                      Text(name, style: context.text.bodyBold),
                    if (!isVisited) ...[
                      if (stop.address case final address?)
                        Text(
                          PlaceTexts.show(address),
                          style: context.text.body,
                        ),
                      if (stop.orderNumber case final number?)
                        Text(
                          '${context.l10n.storeOrderNumber}: ${ltr(number)}',
                          style: context.text.caption,
                        ),
                      if (distance case final distance?)
                        Text(distance, style: context.text.caption),
                      if (place == null)
                        Text(
                          context.l10n.stopWithoutPlace,
                          style: context.text.caption,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (place != null && !isVisited)
            DirectionsButton(
              title: context.l10n.directions,
              place: place,
              kind: isNext ? ButtonKind.primary : ButtonKind.secondary,
            ),
          if (onMark case final onMark?)
            CustomButton(
              title: isVisited
                  ? context.l10n.unmarkStop
                  : context.l10n.markStop,
              kind: ButtonKind.ghost,
              onTap: onMark,
            ),
        ],
      ),
    );
  }
}
