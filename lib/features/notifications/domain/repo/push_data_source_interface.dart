import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';

/// Push messages, and the list of devices that get them.
abstract interface class PushDataSource {
  /// Null when there is no token yet. [tokenChanges] sends it once there is.
  Future<String?> getToken();

  Stream<String> get tokenChanges;

  Future<void> saveDevice(String token);

  Future<void> deleteDevice(String token);

  /// Messages to the old token stop arriving.
  Future<void> deleteToken();

  Future<bool> isAllowed();

  /// Shows the system dialog, unless it was refused before.
  Future<bool> requestPermission();

  /// Whether this phone has shown the driver the dialog before.
  Future<bool> wasPermissionAsked();

  Future<void> markPermissionAsked();

  /// The tapped message that started the app. Sent only once.
  Future<NotificationTarget?> takeLaunchTarget();

  /// Taps while the app was in the background.
  Stream<NotificationTarget> get openedTargets;

  /// Messages that arrive while the app is open.
  Stream<PushMessage> get receivedMessages;

  /// Lets iOS play the sound of a message while the app is open. It shows no
  /// banner of its own then, because the app shows the message.
  Future<void> playSoundWhileOpen();
}
