import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';

abstract interface class AccountDataSource {
  /// Null when nobody is signed in.
  Stream<DriverProfile?> watchProfile();

  Future<void> setNewOrders({required bool isOn});
}
