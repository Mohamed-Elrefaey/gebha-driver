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
      segments: const [
        ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
        ButtonSegment(value: ThemeMode.dark, label: Text('غامق')),
        ButtonSegment(value: ThemeMode.system, label: Text('زي الموبايل')),
      ],
      selected: {mode},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }
}
