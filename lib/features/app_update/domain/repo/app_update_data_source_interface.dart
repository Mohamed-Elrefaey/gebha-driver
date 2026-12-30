import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';

/// The numbers of the update that runs now and of the one that the next start
/// runs. Null is the app as it was installed.
typedef UpdateNumbers = ({int? current, int? next});

abstract interface class AppUpdateDataSource {
  /// Asks the server for a newer update.
  Future<AppUpdate> check();

  /// Can end early while Shorebird downloads the same update by itself, so
  /// compare [numbers] to know that it is on the device.
  Future<void> download();

  Future<UpdateNumbers> numbers();
}
