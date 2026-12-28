import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Icons exported from Figma at the size they are drawn in the design.
enum AppIcons {
  bag('bag', 24),
  box('box', 24),
  tool('tool', 24),
  receipt('receipt', 24),
  user('user', 24),
  bell('bell', 22);

  const AppIcons(this._name, this.size);
  final String _name;
  final double size;

  String get asset => 'assets/icons/$_name.svg';
}

/// Takes its color from the surrounding [IconTheme] unless one is given.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.color});

  final AppIcons icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? IconTheme.of(context).color!;
    return SvgPicture.asset(
      icon.asset,
      width: icon.size,
      height: icon.size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
