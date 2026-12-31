import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The circle of a stop, the same in the list and on the map: the number of a
/// shop, a tick once it is visited, or a home for the customer.
class StopBadge extends StatelessWidget {
  const StopBadge({
    super.key,
    required this.number,
    this.isNext = false,
    this.isVisited = false,
  });

  /// Null for the customer.
  final int? number;
  final bool isNext;
  final bool isVisited;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (null) {
      _ when isVisited => (colors.successSoft, colors.success),
      _ when isNext => (colors.primary, colors.onPrimary),
      _ => (colors.surface, colors.primary),
    };
    return Container(
      width: AppSizes.mapMarker,
      height: AppSizes.mapMarker,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(
          color: isVisited ? colors.success : colors.primary,
          width: AppSizes.borderActive,
        ),
      ),
      child: FittedBox(
        child: switch (number) {
          _ when isVisited => Icon(
            Icons.check,
            color: foreground,
            semanticLabel: context.l10n.stopVisited,
          ),
          final number? => Text(
            '$number',
            style: context.text.bodyBold.copyWith(color: foreground),
          ),
          null => Icon(
            Icons.home_outlined,
            color: foreground,
            semanticLabel: context.l10n.customerHome,
          ),
        },
      ),
    );
  }
}
