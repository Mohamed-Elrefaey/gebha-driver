import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_dimens.dart';

abstract final class AppDialogs {
  /// The route of the loading dialog. Nothing may open on top of it, because its
  /// caller pops whatever is on top.
  static const String loadingRoute = 'loading';

  /// Blocks the screen until the caller pops it with `Navigator.pop(context)`.
  static void showLoadingDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      routeSettings: const RouteSettings(name: loadingRoute),
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: AppSpacing.lg),
              Flexible(child: Text(context.l10n.loadingMessage)),
            ],
          ),
        ),
      ),
    );
  }
}
