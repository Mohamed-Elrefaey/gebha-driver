import 'package:gebha_driver/core/utils/geo_position.dart';

/// `presence/{uid}_driver`, which tells the admin panel that the app is open.
abstract interface class PresenceDataSource {
  /// Who is signed in, now and after every change. Null for nobody.
  Stream<String?> get users;

  /// Without [place] the panel does not show where the driver is any more.
  Future<void> tell(String userId, GeoPosition? place);

  Future<void> leave(String userId);
}
