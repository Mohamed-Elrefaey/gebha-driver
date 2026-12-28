import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// The color tokens of the current theme, read with `context.colors`.
///
/// [AppColors] holds the same light values as constants. Code that uses them
/// directly stays light in the dark theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.onPrimary,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.canvas,
    required this.surface,
    required this.muted,
    required this.line,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
  });

  static const AppPalette light = AppPalette(
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    primarySoft: AppColors.primarySoft,
    onPrimary: AppColors.surface,
    inkPrimary: AppColors.inkPrimary,
    inkSecondary: AppColors.inkSecondary,
    inkTertiary: AppColors.inkTertiary,
    canvas: AppColors.canvas,
    surface: AppColors.surface,
    muted: AppColors.muted,
    line: AppColors.line,
    success: AppColors.success,
    successSoft: AppColors.successSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    danger: AppColors.danger,
    dangerSoft: AppColors.dangerSoft,
  );

  /// The page is true black (the owner's choice), so the pixels of an OLED
  /// screen are off. Cards are lifted by a lighter surface and a border, since
  /// a shadow does not show on black. The colors are not from Figma. They are
  /// muted, because bright saturated colors glow like neon on black.
  static const AppPalette dark = AppPalette(
    primary: Color(0xFF4E938B),
    primaryDark: Color(0xFF9DBFBA),
    primarySoft: Color(0xFF122220),
    onPrimary: Color(0xFF06110F),
    inkPrimary: Color(0xFFF3F5F4),
    inkSecondary: Color(0xFFB9C0BD),
    inkTertiary: Color(0xFF8C9490),
    canvas: Color(0xFF000000),
    surface: Color(0xFF121514),
    muted: Color(0xFF202524),
    line: Color(0xFF303735),
    success: Color(0xFF6F9C7C),
    successSoft: Color(0xFF15231A),
    warning: Color(0xFFB5966A),
    warningSoft: Color(0xFF262014),
    danger: Color(0xFFC4857C),
    dangerSoft: Color(0xFF2B1A18),
  );

  final Color primary;
  final Color primaryDark;
  final Color primarySoft;

  /// Text and icons on [primary].
  final Color onPrimary;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color canvas;
  final Color surface;
  final Color muted;
  final Color line;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;

  @override
  AppPalette copyWith({
    Color? primary,
    Color? primaryDark,
    Color? primarySoft,
    Color? onPrimary,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? canvas,
    Color? surface,
    Color? muted,
    Color? line,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
  }) => AppPalette(
    primary: primary ?? this.primary,
    primaryDark: primaryDark ?? this.primaryDark,
    primarySoft: primarySoft ?? this.primarySoft,
    onPrimary: onPrimary ?? this.onPrimary,
    inkPrimary: inkPrimary ?? this.inkPrimary,
    inkSecondary: inkSecondary ?? this.inkSecondary,
    inkTertiary: inkTertiary ?? this.inkTertiary,
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    success: success ?? this.success,
    successSoft: successSoft ?? this.successSoft,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    danger: danger ?? this.danger,
    dangerSoft: dangerSoft ?? this.dangerSoft,
  );

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      primary: mix(primary, other.primary),
      primaryDark: mix(primaryDark, other.primaryDark),
      primarySoft: mix(primarySoft, other.primarySoft),
      onPrimary: mix(onPrimary, other.onPrimary),
      inkPrimary: mix(inkPrimary, other.inkPrimary),
      inkSecondary: mix(inkSecondary, other.inkSecondary),
      inkTertiary: mix(inkTertiary, other.inkTertiary),
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
    );
  }
}

/// [AppTextStyles] in the ink colors of a palette, read with `context.text`.
class AppText {
  const AppText(this._colors);

  final AppPalette _colors;

  TextStyle get display =>
      AppTextStyles.display.copyWith(color: _colors.inkPrimary);
  TextStyle get title =>
      AppTextStyles.title.copyWith(color: _colors.inkPrimary);
  TextStyle get heading =>
      AppTextStyles.heading.copyWith(color: _colors.inkPrimary);
  TextStyle get body => AppTextStyles.body.copyWith(color: _colors.inkPrimary);
  TextStyle get bodyBold =>
      AppTextStyles.bodyBold.copyWith(color: _colors.inkPrimary);
  TextStyle get caption =>
      AppTextStyles.caption.copyWith(color: _colors.inkSecondary);
  TextStyle get captionBold =>
      AppTextStyles.captionBold.copyWith(color: _colors.inkPrimary);
  TextStyle get micro =>
      AppTextStyles.micro.copyWith(color: _colors.inkSecondary);
}

extension AppThemeContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  AppText get text => AppText(colors);
}
