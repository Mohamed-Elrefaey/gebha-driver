import 'package:flutter/foundation.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';

/// The links that open directions in the maps app of the phone. Each list is in
/// the order to try them, and the last one also works in a browser.
abstract final class MapLinks {
  /// The most stops that a Google Maps link takes: nine on the way, and the end.
  static const int maxStops = 10;

  /// The way from here to [place]: Apple Maps on an iPhone, and Google Maps
  /// elsewhere.
  static List<Uri> way(GeoPosition place, TargetPlatform platform) => [
    if (platform == TargetPlatform.iOS)
      Uri.https('maps.apple.com', '/', {'daddr': _text(place), 'dirflg': 'd'})
    else
      // Starts the navigation at once.
      Uri.parse('google.navigation:q=${_text(place)}&mode=d'),
    _google([place]),
  ];

  /// The way from here through [stops], which has at least one. A link of Apple
  /// Maps does not take several stops reliably, so an iPhone gets the first.
  static List<Uri> route(List<GeoPosition> stops, TargetPlatform platform) =>
      platform == TargetPlatform.iOS || stops.length == 1
      ? way(stops.first, platform)
      : [_google(stops.take(maxStops).toList())];

  static Uri _google(List<GeoPosition> stops) =>
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': _text(stops.last),
        if (stops.length > 1)
          'waypoints': stops.take(stops.length - 1).map(_text).join('|'),
        'travelmode': 'driving',
      });

  static String _text(GeoPosition place) =>
      '${place.latitude},${place.longitude}';
}
