import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/utils/map_links.dart';

/// Opens the other apps of the phone. Each answer is false when it could not.
@lazySingleton
class PhoneApps {
  const PhoneApps();

  /// Shows [phone] in the phone's dialer. The person still has to press call.
  Future<bool> dial(String phone) => _open(Uri(scheme: 'tel', path: phone));

  /// The way from here to [place], in the maps app or the browser.
  Future<bool> showWay(GeoPosition place) =>
      _openFirst(MapLinks.way(place, defaultTargetPlatform));

  /// Whether [showRoute] opens all of the stops, or only the first.
  bool get opensWholeRoute => defaultTargetPlatform != TargetPlatform.iOS;

  /// The way from here through [stops], which has at least one.
  Future<bool> showRoute(List<GeoPosition> stops) =>
      _openFirst(MapLinks.route(stops, defaultTargetPlatform));

  Future<bool> _openFirst(List<Uri> links) async {
    for (final link in links) {
      if (await _open(link)) return true;
    }
    return false;
  }

  Future<bool> _open(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } on Exception {
      // Some phones throw when they have no app for the link.
      return false;
    }
  }
}
