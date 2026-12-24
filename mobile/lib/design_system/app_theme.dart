import 'package:material_ui/material_ui.dart';

import 'design_tokens.dart';

abstract final class LifeLinkTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? LLColors.deepCrimson : LLColors.pureWhite;
    final background = isDark ? LLColors.deepShadow : LLColors.pearlMist;
    final foreground = isDark ? LLColors.pureWhite : LLColors.deepShadow;
    final scheme =
        (isDark ? const ColorScheme.dark() : const ColorScheme.light())
            .copyWith(
              primary: LLColors.lifeRed,
              onPrimary: LLColors.pureWhite,
              primaryContainer: isDark
                  ? LLColors.deepCrimson
                  : LLColors.redTint50,
              onPrimaryContainer: LLColors.pureWhite,
              secondary: isDark ? LLColors.redTint50 : LLColors.deepCrimson,
              onSecondary: LLColors.pureWhite,
              secondaryContainer: isDark
                  ? LLColors.deepCrimson
                  : LLColors.pearlMist,
              onSecondaryContainer: foreground,
              tertiary: LLColors.redTint25,
              onTertiary: LLColors.pureWhite,
              tertiaryContainer: isDark
                  ? LLColors.deepCrimson
                  : LLColors.pearlMist,
              onTertiaryContainer: foreground,
              surface: surface,
              onSurface: foreground,
              surfaceTint: LLColors.lifeRed,
              inverseSurface: LLColors.deepCrimson,
              onInverseSurface: LLColors.pureWhite,
              inversePrimary: LLColors.redTint50,
              error: LLColors.lifeRed,
              onError: LLColors.pureWhite,
              outline: isDark ? LLColors.redTint50 : LLColors.redTint25,
              outlineVariant: isDark
                  ? LLColors.deepCrimson
                  : LLColors.pearlMist,
              shadow: LLColors.deepShadow,
              scrim: LLColors.deepShadow,
            );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: LLTypography.latin,
          fontFamilyFallback: const [LLTypography.urdu],
          color: foreground,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: isDark ? 1 : 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LLRadii.card),
          side: BorderSide(color: foreground.withValues(alpha: 0.10)),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LLRadii.input),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LLRadii.input),
          borderSide: BorderSide(color: scheme.outline),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      fontFamily: LLTypography.latin,
      fontFamilyFallback: const [LLTypography.urdu],
      textTheme: Typography.material2021().black.apply(
        fontFamily: LLTypography.latin,
        fontFamilyFallback: const [LLTypography.urdu],
        bodyColor: foreground,
        displayColor: foreground,
      ),
    );
    return base.copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(LLSpacing.touchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LLRadii.button),
          ),
          textStyle: const TextStyle(
            fontFamily: LLTypography.latin,
            fontFamilyFallback: [LLTypography.urdu],
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(LLSpacing.touchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LLRadii.button),
          ),
          textStyle: const TextStyle(
            fontFamily: LLTypography.latin,
            fontFamilyFallback: [LLTypography.urdu],
          ),
        ),
      ),
    );
  }
}
