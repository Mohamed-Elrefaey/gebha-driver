import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Cairo type scale. Heights are the Figma line height divided by font size.
abstract final class AppTextStyles {
  static const String fontFamily = 'Cairo';

  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 40 / 28,
    fontWeight: FontWeight.w700,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 32 / 22,
    fontWeight: FontWeight.w700,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkPrimary,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 28 / 18,
    fontWeight: FontWeight.w600,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 24 / 15,
    fontWeight: FontWeight.w400,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkPrimary,
  );

  static const TextStyle bodyBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 24 / 15,
    fontWeight: FontWeight.w700,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w400,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkSecondary,
  );

  static const TextStyle captionBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w600,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkPrimary,
  );

  static const TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w400,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    color: AppColors.inkSecondary,
  );
}
