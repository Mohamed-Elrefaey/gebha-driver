import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

/// Screen title, with a round back button when there is a screen to go back to.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          if (Navigator.canPop(context))
            SizedBox.square(
              dimension: AppSizes.touchTarget,
              child: IconButton(
                tooltip: context.l10n.back,
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => Navigator.maybePop(context),
                // Drawn smaller than the area that takes the tap.
                icon: Container(
                  width: AppSizes.headerButton,
                  height: AppSizes.headerButton,
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.line),
                  ),
                  // Mirrored in RTL, so it always points back.
                  child: Icon(
                    Icons.chevron_left,
                    color: context.colors.inkPrimary,
                  ),
                ),
              ),
            ),
          Expanded(child: Text(title, style: context.text.title)),
        ],
      ),
    );
  }
}
