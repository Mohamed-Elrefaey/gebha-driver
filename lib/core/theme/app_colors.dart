import 'package:material_ui/material_ui.dart';

/// Gebha v2 color tokens. Names follow the Figma variables.
abstract final class AppColors {
  // brand
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF0B5A54);
  static const Color primarySoft = Color(0xFFE3F3F0);

  // ink
  static const Color inkPrimary = Color(0xFF111815);
  static const Color inkSecondary = Color(0xFF4B5450);
  static const Color inkTertiary = Color(0xFF8A918D);

  // bg / line
  static const Color canvas = Color(0xFFF7F5F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFFEFECE4);
  static const Color line = Color(0xFFE4E0D6);

  // status
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFE7F6EC);
  static const Color warning = Color(0xFFB7791F);
  static const Color warningSoft = Color(0xFFFFF4E0);
  static const Color danger = Color(0xFFC0392B);
  static const Color dangerSoft = Color(0xFFFDECEA);
}
