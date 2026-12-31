import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/orders/presentation/view/map/map_tiles.dart';
import 'package:gebha_driver/features/orders/presentation/view/map/route_map.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/stop_badge.dart';
import 'package:injectable/injectable.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// A map made of the pictures of [MapTiles.forBuild].
@LazySingleton(as: RouteMap)
class TileRouteMap implements RouteMap {
  const TileRouteMap();

  static final MapTiles? _tiles = MapTiles.forBuild();

  @override
  bool get isAvailable => _tiles != null;

  @override
  Widget build({
    required List<RouteMarker> stops,
    required ValueListenable<GeoPosition?> driver,
  }) => RouteMapView(tiles: _tiles!, stops: stops, driver: driver);
}

class RouteMapView extends StatefulWidget {
  const RouteMapView({
    super.key,
    required this.tiles,
    required this.stops,
    required this.driver,
    this.tileProvider,
  });

  final MapTiles tiles;
  final List<RouteMarker> stops;
  final ValueListenable<GeoPosition?> driver;

  /// Replaces the network in tests.
  final TileProvider? tileProvider;

  @override
  State<RouteMapView> createState() => _RouteMapViewState();
}

class _RouteMapViewState extends State<RouteMapView> {
  static const double _minZoom = 6;
  static const double _maxZoom = 19;

  /// Close enough to see the streets.
  static const double _streetZoom = 16;

  final _controller = MapController();

  /// True once a tile has arrived or failed.
  bool _hasTiles = false;
  late bool _hasDriver = widget.driver.value != null;

  @override
  void initState() {
    super.initState();
    widget.driver.addListener(_onDriver);
  }

  @override
  void didUpdateWidget(RouteMapView old) {
    super.didUpdateWidget(old);
    if (old.driver != widget.driver) {
      old.driver.removeListener(_onDriver);
      widget.driver.addListener(_onDriver);
    }
    if (!listEquals(_placesOf(old), _placesOf(widget))) _fitLater();
  }

  @override
  void dispose() {
    widget.driver.removeListener(_onDriver);
    _controller.dispose();
    super.dispose();
  }

  static List<GeoPosition> _placesOf(RouteMapView view) => [
    for (final stop in view.stops) stop.place,
  ];

  /// Shows the driver when their place is first known. After that the map stays
  /// where they left it.
  void _onDriver() {
    if (_hasDriver || widget.driver.value == null) return;
    _hasDriver = true;
    _fitLater();
  }

  /// The map cannot move while it is being built.
  void _fitLater() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _controller.fitCamera(_fit);
  });

  /// Tiles report while the map is building, so this waits for the frame.
  void _showTiles() {
    if (_hasTiles) return;
    scheduleMicrotask(() {
      if (mounted && !_hasTiles) setState(() => _hasTiles = true);
    });
  }

  void _zoomBy(double step) {
    final MapCamera(:center, :zoom) = _controller.camera;
    _controller.move(center, (zoom + step).clamp(_minZoom, _maxZoom));
  }

  static LatLng _toLatLng(GeoPosition place) =>
      LatLng(place.latitude, place.longitude);

  /// The driver, then the stops in their order.
  List<LatLng> _line(GeoPosition? driver) => [
    if (driver != null) _toLatLng(driver),
    for (final stop in widget.stops) _toLatLng(stop.place),
  ];

  CameraFit get _fit => CameraFit.coordinates(
    coordinates: _line(widget.driver.value),
    padding: const EdgeInsets.all(AppSpacing.section),
    maxZoom: _streetZoom,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCameraFit: _fit,
            minZoom: _minZoom,
            maxZoom: _maxZoom,
            backgroundColor: colors.muted,
            // One finger scrolls the page around the map.
            interactionOptions: const InteractionOptions(
              flags:
                  InteractiveFlag.pinchZoom |
                  InteractiveFlag.pinchMove |
                  InteractiveFlag.doubleTapZoom,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: isDark
                  ? widget.tiles.darkUrl
                  : widget.tiles.lightUrl,
              userAgentPackageName: 'online.gebha.driver',
              tileProvider: widget.tileProvider,
              tileBuilder: (context, child, tile) {
                if (tile.readyToDisplay) _showTiles();
                return child;
              },
              errorTileCallback: (_, _, _) => _showTiles(),
            ),
            ValueListenableBuilder(
              valueListenable: widget.driver,
              builder: (context, driver, _) => PolylineLayer(
                polylines: [
                  Polyline(
                    points: _line(driver),
                    color: colors.primary,
                    strokeWidth: 3,
                    // Dashed, because it is not the road.
                    pattern: StrokePattern.dashed(segments: const [10, 8]),
                  ),
                ],
              ),
            ),
            MarkerLayer(
              markers: [
                // The next stop is on top of the others.
                for (final (index, stop)
                    in widget.stops.indexed.toList().reversed)
                  Marker(
                    point: _toLatLng(stop.place),
                    width: AppSizes.mapMarker,
                    height: AppSizes.mapMarker,
                    child: StopBadge(number: stop.number, isNext: index == 0),
                  ),
              ],
            ),
            ValueListenableBuilder(
              valueListenable: widget.driver,
              builder: (context, driver, _) => MarkerLayer(
                markers: [
                  if (driver != null)
                    Marker(
                      point: _toLatLng(driver),
                      width: AppSizes.mapMarker,
                      height: AppSizes.mapMarker,
                      child: const _DriverMarker(),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (!_hasTiles)
          const Skeleton(
            child: SkeletonBox(height: double.infinity, radius: 0),
          ),
        PositionedDirectional(
          top: AppSpacing.sm,
          end: AppSpacing.sm,
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              _button(Icons.add, context.l10n.zoomIn, () => _zoomBy(1)),
              _button(Icons.remove, context.l10n.zoomOut, () => _zoomBy(-1)),
              _button(
                Icons.zoom_out_map,
                context.l10n.showWholeRoute,
                () => _controller.fitCamera(_fit),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          bottom: 0,
          start: 0,
          child: ColoredBox(
            color: colors.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                widget.tiles.attribution,
                textDirection: TextDirection.ltr,
                style: context.text.micro,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _button(IconData icon, String tooltip, VoidCallback onPressed) =>
      IconButton(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSizes.touchTarget),
          backgroundColor: context.colors.surface,
          foregroundColor: context.colors.primary,
          side: BorderSide(color: context.colors.line),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
      );
}

class _DriverMarker extends StatelessWidget {
  const _DriverMarker();

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.yourPlace,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.warning,
        shape: BoxShape.circle,
        border: Border.all(
          color: context.colors.surface,
          width: AppSizes.borderActive,
        ),
      ),
      child: Icon(
        Icons.two_wheeler,
        size: AppSizes.spinner,
        color: context.colors.surface,
      ),
    ),
  );
}
