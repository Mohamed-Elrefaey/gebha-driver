import 'package:flutter/foundation.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:material_ui/material_ui.dart';

/// A stop on the map.
class RouteMarker {
  const RouteMarker({required this.place, this.number});

  final GeoPosition place;

  /// Of a shop, the one it has in the list. Null for the customer.
  final int? number;
}

/// The map of an order. To change its provider, write another implementation
/// and register that one instead; nothing else knows which map is used.
abstract interface class RouteMap {
  /// False when this build has no key, and so no map to show.
  bool get isAvailable;

  /// A line joins [driver] and the [stops], which has at least one, in their
  /// order. The marker of [driver] moves with its value.
  Widget build({
    required List<RouteMarker> stops,
    required ValueListenable<GeoPosition?> driver,
  });
}
