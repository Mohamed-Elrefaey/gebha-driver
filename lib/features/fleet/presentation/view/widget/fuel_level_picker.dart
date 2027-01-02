import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:material_ui/material_ui.dart';

/// A gauge of five steps.
class FuelLevelPicker extends StatelessWidget {
  const FuelLevelPicker({
    super.key,
    required this.level,
    required this.onChanged,
  });

  static const double _height = 64;

  final FuelLevel? level;
  final ValueChanged<FuelLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      spacing: AppSpacing.tight,
      children: [
        for (final option in FuelLevel.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: option == level,
              inMutuallyExclusiveGroup: true,
              child: Material(
                color: option == level ? colors.primary : colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  side: BorderSide(
                    color: option == level ? colors.primary : colors.line,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(option),
                  child: SizedBox(
                    height: _height,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            option.label(context.l10n),
                            style: context.text.captionBold.copyWith(
                              color: option == level
                                  ? colors.onPrimary
                                  : colors.inkPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
