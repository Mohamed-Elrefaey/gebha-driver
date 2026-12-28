import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

/// The app's tile: black on the light page and [AppPalette.primary] on the
/// dark one, where black would not show (the owner's choice).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final image = Image.asset('assets/image/Group.png');
    if (Theme.of(context).brightness == Brightness.light) return image;
    return ColorFiltered(
      colorFilter: _blackTo(context.colors.primary),
      child: image,
    );
  }

  /// Black becomes [color], and white stays white.
  static ColorFilter _blackTo(Color color) => ColorFilter.matrix([
    for (final (index, part) in [color.r, color.g, color.b].indexed) ...[
      for (var i = 0; i < 4; i++) i == index ? 1 - part : 0,
      part * 255,
    ],
    ...[0, 0, 0, 1, 0],
  ]);
}
