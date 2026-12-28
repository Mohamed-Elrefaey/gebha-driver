import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';

/// Rounded square that holds a card's icon.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.size,
    required this.background,
    required this.foreground,
  });

  final AppIcons icon;
  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: AppIcon(icon, color: foreground),
    );
  }
}
