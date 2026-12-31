import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:gebha_driver/core/utils/geo_position.dart';

/// Opens the other apps of the phone. Each answer is false when it could not.
@lazySingleton
class PhoneApps {
  const PhoneApps();

  /// Shows [phone] in the phone's dialer. The person still has to press call.
  Future<bool> dial(String phone) => _open(Uri(scheme: 'tel', path: phone));

  /// The way from here to [place], in Google Maps or the browser.
  Future<bool> showWay(GeoPosition place) => _open(
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${place.latitude},${place.longitude}',
      'travelmode': 'driving',
    }),
  );

  Future<bool> _open(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } on Exception {
      // Some phones throw when they have no app for the link.
      return false;
    }
  }
}
