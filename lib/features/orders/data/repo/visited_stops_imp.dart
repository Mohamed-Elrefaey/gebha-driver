import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/features/orders/domain/repo/visited_stops_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: VisitedStops)
class DeviceVisitedStops implements VisitedStops {
  const DeviceVisitedStops(this._auth);

  final FirebaseAuth _auth;

  /// With the user's id, so the next user of the device starts without marks.
  String _key(String orderId) =>
      'visited_stops_${_auth.currentUser?.uid}_$orderId';

  @override
  Future<List<String>> read(String orderId) async =>
      (await SharedPreferences.getInstance()).getStringList(_key(orderId)) ??
      const [];

  @override
  Future<void> save(String orderId, List<String> stopIds) async {
    final storage = await SharedPreferences.getInstance();
    if (stopIds.isEmpty) {
      await storage.remove(_key(orderId));
    } else {
      await storage.setStringList(_key(orderId), stopIds);
    }
  }
}
