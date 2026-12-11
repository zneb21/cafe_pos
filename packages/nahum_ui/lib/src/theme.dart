import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the Paper (day) and Night Shift themes.
abstract final class NahumTheme {
  static ThemeData paper() => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: NahumColors.rust,
      onPrimary: NahumColors.paper,
      primaryContainer: NahumColors.tan,
      onPrimaryContainer: NahumColors.rustDark,
      secondary: NahumColors.olive,
      onSecondary: NahumColors.paper,
      tertiary: NahumColors.orange,
      onTertiary: NahumColors.paper,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: NahumColors.paper,
      onSurface: NahumColors.text,
      surfaceContainerLowest: NahumColors.field,
      surfaceContainerLow: NahumColors.paper,
      surfaceContainer: NahumColors.cream,
      surfaceContainerHigh: NahumColors.tan,
      surfaceContainerHighest: NahumColors.sand,
      onSurfaceVariant: Color(0xFF6E4A33),
      outline: NahumColors.line,
      outlineVariant: Color(0x1A89330A),
    ),
    background: NahumColors.cream,
  );

  static ThemeData nightShift() => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: NahumColors.nightAccent,
      onPrimary: NahumColors.nightBackground,
      primaryContainer: NahumColors.nightRaised,
      onPrimaryContainer: NahumColors.nightText,
      secondary: Color(0xFFB7C27A),
      onSecondary: NahumColors.nightBackground,
      tertiary: NahumColors.sand,
      onTertiary: NahumColors.nightBackground,
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: NahumColors.nightSurface,
      onSurface: NahumColors.nightText,
      surfaceContainerLowest: NahumColors.nightBackground,
      surfaceContainerLow: NahumColors.nightSurface,
      surfaceContainer: NahumColors.nightSurface,
      surfaceContainerHigh: NahumColors.nightRaised,
      surfaceContainerHighest: Color(0xFF443022),
      onSurfaceVariant: Color(0xFFCDB69A),
      outline: Color(0x33F3E4CC),
      outlineVariant: Color(0x1AF3E4CC),
    ),
    background: NahumColors.nightBackground,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color background,
  }) {
    const body = NahumFonts.body;
    const pkg = NahumFonts.package;
    TextStyle display(double size) => TextStyle(
      fontFamily: 'packages/$pkg/${NahumFonts.display}',
      fontFamilyFallback: NahumFonts.fallback,
      fontSize: size,
      height: 1.05,
      letterSpacing: 0.5,
      color: scheme.primary,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'packages/$pkg/$body',
      fontFamilyFallback: NahumFonts.fallback,
      scaffoldBackgroundColor: background,
      splashFactory: NoSplash.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );

    final text = base.textTheme
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface)
        .copyWith(
          displayLarge: display(56),
          displayMedium: display(40),
          displaySmall: display(32),
          headlineLarge: display(28),
          headlineMedium: display(24),
          headlineSmall: display(20),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 16),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 14),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        );

    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(NahumRadius.small),
    );

    return base.copyWith(
      textTheme: text,
      dividerTheme: DividerThemeData(color: scheme.outline, space: 1),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(NahumRadius.card),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(NahumTargets.min, NahumTargets.register),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(NahumTargets.min, NahumTargets.min),
          shape: shape,
          side: BorderSide(color: scheme.outline),
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(NahumTargets.min, NahumTargets.min),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outline),
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        checkmarkColor: scheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: NahumRadius.card),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(NahumRadius.card),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.surface),
        actionTextColor: scheme.primaryContainer,
        shape: shape,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Prices use tabular figures so columns of numbers line up.
extension NahumTextStyles on TextStyle {
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
