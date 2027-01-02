import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// One subject of the shift, such as the vehicle: a title and what is known of it.
class ShiftCard extends StatelessWidget {
  const ShiftCard({
    super.key,
    required this.icon,
    required this.title,
    this.details = const [],
    this.child,
    this.onTap,
  });

  final IconData icon;
  final String title;

  /// The name of each detail and its value.
  final List<(String, String)> details;

  /// Under the details.
  final Widget? child;

  /// Opens more of the subject, with an arrow that says so.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              ExcludeSemantics(child: Icon(icon, color: colors.primaryDark)),
              Expanded(child: Text(title, style: context.text.heading)),
              if (onTap != null)
                // Mirrored in RTL.
                Icon(Icons.chevron_right, color: colors.inkTertiary),
            ],
          ),
          for (final (name, value) in details)
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: AppSpacing.md,
                children: [
                  Flexible(child: Text(name, style: context.text.caption)),
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: context.text.captionBold,
                    ),
                  ),
                ],
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}
