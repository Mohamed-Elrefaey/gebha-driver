import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses the light theme, the dark theme or the one of the phone.
class ThemeModePicker extends StatelessWidget {
  const ThemeModePicker({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ThemeMode>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: ThemeMode.light,
          label: Text(context.l10n.themeLight),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          label: Text(context.l10n.themeDark),
        ),
        ButtonSegment(
          value: ThemeMode.system,
          label: Text(context.l10n.themeSystem),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }
}
