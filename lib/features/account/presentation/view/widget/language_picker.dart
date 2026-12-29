import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses the language of the app. Each one is written in its own language, so
/// that a user who cannot read the other finds it.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({
    super.key,
    required this.locale,
    required this.onChanged,
  });

  final Locale locale;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<Locale>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: LocaleCubit.arabic,
          label: Text(context.l10n.languageArabic),
        ),
        ButtonSegment(
          value: LocaleCubit.english,
          label: Text(context.l10n.languageEnglish),
        ),
      ],
      selected: {locale},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }
}
