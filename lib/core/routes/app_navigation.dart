import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/app_dialogs.dart';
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
    if (_topOf(navigator)?.settings.name == route) return;
    navigator.pushNamedAndRemoveUntil(route, (_) => false);
  }

  /// Waits while the loading dialog is open. Its caller pops whatever is on top,
  /// so nothing may open over it.
  Future<void> whenNotLoading() async {
    while (true) {
      final navigator = navigatorKey.currentState;
      final top = navigator == null ? null : _topOf(navigator);
      if (top?.settings.name != AppDialogs.loadingRoute) return;
      await top!.popped;
    }
  }

  /// Opens [route] on top of the others, unless it is there already.
  void open(RouteSettings route) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    if (isOnTop(route)) return;
    navigator.pushNamed(route.name!, arguments: route.arguments);
  }

  bool isOnTop(RouteSettings route) {
    final navigator = navigatorKey.currentState;
    final top = navigator == null ? null : _topOf(navigator)?.settings;
    return top?.name == route.name && top?.arguments == route.arguments;
  }

  static Route<dynamic>? _topOf(NavigatorState navigator) {
    Route<dynamic>? top;
    // Pops nothing. It is how a navigator tells which route is on top.
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    return top;
  }
}
