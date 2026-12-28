import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

import 'app_icon.dart';
import 'custom_button.dart';

/// Fills a list that has nothing to show, and offers what to do next.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionTitle,
    this.onAction,
  });

  final AppIcons icon;
  final String title;
  final String? message;

  /// The button is hidden when this is null.
  final String? actionTitle;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          Container(
            width: AppSizes.emptyIcon,
            height: AppSizes.emptyIcon,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: AppIcon(icon, color: context.colors.primary),
          ),
          Text(title, style: context.text.heading, textAlign: TextAlign.center),
          if (message case final message?)
            Text(
              message,
              style: context.text.caption,
              textAlign: TextAlign.center,
            ),
          if (actionTitle case final actionTitle?)
            CustomButton(title: actionTitle, width: null, onTap: onAction),
        ],
      ),
    );
  }
}
