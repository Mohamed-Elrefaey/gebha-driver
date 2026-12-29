import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

/// A short error next to the thing that failed, with an optional retry.
class InlineError extends StatelessWidget {
  const InlineError({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: AppSpacing.tight,
        children: [
          Icon(
            Icons.error_outline,
            size: AppSizes.statusIcon,
            color: context.colors.danger,
          ),
          Expanded(
            child: Text(
              message,
              style: context.text.caption.copyWith(
                color: context.colors.danger,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.square(AppSizes.touchTarget),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              onPressed: onRetry,
              child: Text(context.l10n.tryAgain),
            ),
        ],
      ),
    );
  }
}
