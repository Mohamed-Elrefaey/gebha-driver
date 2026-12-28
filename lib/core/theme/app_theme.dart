import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_dimens.dart';
import 'app_palette.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(AppPalette.light, Brightness.light);
  static final ThemeData dark = _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette colors, Brightness brightness) {
    final text = AppText(colors);
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      extensions: [colors],
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: _colorScheme(colors, brightness),
      scaffoldBackgroundColor: colors.canvas,
      textTheme: _textTheme(text),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas,
        foregroundColor: colors.inkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.title,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          disabledBackgroundColor: colors.muted,
          disabledForegroundColor: colors.inkTertiary,
          minimumSize: _buttonSize,
          padding: _buttonPadding,
          shape: _buttonShape,
          textStyle: text.bodyBold,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: colors.surface,
          foregroundColor: colors.inkPrimary,
          disabledForegroundColor: colors.inkTertiary,
          side: BorderSide(color: colors.line),
          minimumSize: _buttonSize,
          padding: _buttonPadding,
          shape: _buttonShape,
          textStyle: text.bodyBold,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          disabledForegroundColor: colors.inkTertiary,
          minimumSize: _buttonSize,
          padding: _buttonPadding,
          shape: _buttonShape,
          textStyle: text.bodyBold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.card,
        ),
        hintStyle: text.body.copyWith(color: colors.inkTertiary),
        errorStyle: text.caption.copyWith(color: colors.danger),
        border: _inputBorder(colors.line),
        enabledBorder: _inputBorder(colors.line),
        disabledBorder: _inputBorder(colors.line),
        focusedBorder: _inputBorder(colors.primary, width: 1.5),
        errorBorder: _inputBorder(colors.danger),
        focusedErrorBorder: _inputBorder(colors.danger, width: 1.5),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: colors.line),
        ),
      ),
      // The default colors of a switch that is off hardly show.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onPrimary
              : colors.inkTertiary,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : colors.inkTertiary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        titleTextStyle: text.heading,
        contentTextStyle: text.body,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: isDark ? BorderSide(color: colors.line) : BorderSide.none,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? colors.canvas : colors.surface,
        elevation: 0,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.inkTertiary,
        selectedLabelStyle: text.micro,
        unselectedLabelStyle: text.micro,
      ),
    );
  }

  static const Size _buttonSize = Size(64, AppSizes.control);

  static const EdgeInsets _buttonPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.xxl,
  );

  static final OutlinedBorder _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.lg),
  );

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  static ColorScheme _colorScheme(AppPalette colors, Brightness brightness) =>
      ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        primaryContainer: colors.primarySoft,
        onPrimaryContainer: colors.primaryDark,
        secondary: colors.primaryDark,
        onSecondary: colors.onPrimary,
        secondaryContainer: colors.primarySoft,
        onSecondaryContainer: colors.primaryDark,
        error: colors.danger,
        onError: colors.onPrimary,
        errorContainer: colors.dangerSoft,
        onErrorContainer: colors.danger,
        surface: colors.surface,
        onSurface: colors.inkPrimary,
        onSurfaceVariant: colors.inkSecondary,
        surfaceContainerHighest: colors.muted,
        outline: colors.line,
        outlineVariant: colors.line,
        surfaceTint: Colors.transparent,
      );

  static TextTheme _textTheme(AppText text) => TextTheme(
    displayLarge: text.display,
    displayMedium: text.display,
    displaySmall: text.display,
    headlineLarge: text.display,
    headlineMedium: text.title,
    headlineSmall: text.title,
    titleLarge: text.title,
    titleMedium: text.heading,
    titleSmall: text.bodyBold,
    bodyLarge: text.body,
    bodyMedium: text.body,
    bodySmall: text.caption,
    labelLarge: text.bodyBold,
    labelMedium: text.captionBold,
    labelSmall: text.micro,
  );
}
