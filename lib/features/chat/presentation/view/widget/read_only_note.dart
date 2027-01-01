import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// In the place of the composer, says why nothing can be written.
class ReadOnlyNote extends StatelessWidget {
  const ReadOnlyNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    color: context.colors.muted,
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Text(text, style: context.text.caption, textAlign: TextAlign.center),
  );
}
