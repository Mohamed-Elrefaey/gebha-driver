import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Where the application stands, with an icon in the color of [tone].
class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.lines,
  });

  final IconData icon;
  final ChipTone tone;
  final String title;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = tone.of(context.colors);
    return AppCard(
      onTap: null,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          spacing: AppSpacing.sm,
          children: [
            CircleAvatar(
              radius: AppSizes.emptyIcon / 2,
              backgroundColor: background,
              child: Icon(
                icon,
                size: AppSizes.emptyIcon / 2,
                color: foreground,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.heading.copyWith(color: foreground),
            ),
            ...lines,
          ],
        ),
      ),
    );
  }
}
