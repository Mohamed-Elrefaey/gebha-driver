import 'package:gebha_driver/core/routes/app_navigation.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

/// Opens what a tapped notification is about, from a push or from the inbox.
@injectable
class NotificationOpener {
  const NotificationOpener(this._session, this._navigation);

  final Session _session;
  final AppNavigation _navigation;

  Future<void> open(NotificationTarget target) async {
    if (target.type == NotificationType.driverReview) {
      // The answer may have changed what the account can open.
      await _session.refresh();
      return _navigation.openStartOf(_session.access);
    }
    await _navigation.whenNotLoading();
    // Everything else is only for drivers.
    if (_session.access != AccountAccess.driver) return;
    _navigation.open(_routeOf(target));
  }

  /// Whether the screen that [open] would show is on top already.
  bool isShowing(NotificationTarget target) =>
      _navigation.isOnTop(_routeOf(target));

  static RouteSettings _routeOf(NotificationTarget target) => switch (target) {
    NotificationTarget(supportChatId: String()) => const RouteSettings(
      name: AppRoutes.supportChat,
    ),
    NotificationTarget(type: NotificationType.chat, :final orderId?) =>
      RouteSettings(name: AppRoutes.chat, arguments: orderId),
    NotificationTarget(type: NotificationType.errand, :final errandId?) =>
      RouteSettings(name: AppRoutes.errand, arguments: errandId),
    NotificationTarget(
      type: NotificationType.availableOrder,
      :final orderId?,
    ) =>
      RouteSettings(name: AppRoutes.availableOrder, arguments: orderId),
    NotificationTarget(type: NotificationType.order, :final orderId?) =>
      RouteSettings(name: AppRoutes.order, arguments: orderId),
    _ => const RouteSettings(name: AppRoutes.notifications),
  };
}
