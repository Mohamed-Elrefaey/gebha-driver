import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_dimens.dart';

abstract final class AppDialogs {
  /// Blocks the screen until the caller pops it with `Navigator.pop(context)`.
  static void showLoadingDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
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
