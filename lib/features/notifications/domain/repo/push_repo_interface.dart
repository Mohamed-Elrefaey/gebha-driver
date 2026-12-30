import 'package:gebha_driver/core/networking/result_api.dart';

import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';

abstract interface class PushRepo {
  /// Saves this device for the signed-in user, now and when its token changes.
  Future<ResultApi<void>> registerDevice();

  /// Stops push messages to this device. Call it before the session ends.
  Future<ResultApi<void>> unregisterDevice();

  Future<ResultApi<bool>> isAllowed();

  Future<ResultApi<bool>> requestPermission();

  /// Asks only the first time on this phone, and then answers [isAllowed].
  Future<ResultApi<bool>> requestPermissionOnce();

  /// Taps on push messages, starting with the one that opened the app.
  Stream<NotificationTarget> watchOpened();

  /// Messages that arrive while the app is open. The phone shows no banner for
  /// them, so the app has to.
  Stream<PushMessage> watchReceived();
}
