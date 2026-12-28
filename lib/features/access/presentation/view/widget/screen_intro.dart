import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The title of a screen that cannot be left, and a line under it.
class ScreenIntro extends StatelessWidget {
  const ScreenIntro({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.xs,
      children: [
        Text(title, textAlign: TextAlign.center, style: context.text.title),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: context.text.caption,
        ),
      ],
    );
  }
}
