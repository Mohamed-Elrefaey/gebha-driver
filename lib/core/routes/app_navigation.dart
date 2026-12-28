import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

/// Opens screens from outside the widget tree, when the account changes.
@lazySingleton
class AppNavigation {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  /// Closes everything and opens the first screen of an account with [access],
  /// unless it is open already.
  void openStartOf(AccountAccess access) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    final route = AppRoutes.startOf(access);
    String? current;
    // Pops nothing. It is how a navigator tells which route is on top.
    navigator.popUntil((top) {
      current = top.settings.name;
      return true;
    });
    if (current == route) return;
    navigator.pushNamedAndRemoveUntil(route, (_) => false);
  }
}
