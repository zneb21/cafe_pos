import 'package:flutter/material.dart';

import 'look.dart';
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
      secondaryContainer: Color(0xFFE4E3B8),
      onSecondaryContainer: Color(0xFF33390F),
      tertiary: NahumColors.orangeText,
      onTertiary: NahumColors.paper,
      tertiaryContainer: Color(0xFFF7D9AE),
      onTertiaryContainer: Color(0xFF5C2A05),
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF7A130D),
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
    look: NahumLook.paper,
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
      secondaryContainer: Color(0xFF3D4420),
      onSecondaryContainer: Color(0xFFE3E9BC),
      tertiary: NahumColors.sand,
      onTertiary: NahumColors.nightBackground,
      tertiaryContainer: Color(0xFF55391A),
      onTertiaryContainer: Color(0xFFF7DDB4),
      errorContainer: Color(0xFF6E1F1A),
      onErrorContainer: Color(0xFFF9DEDC),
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
    look: NahumLook.chalk,
  );

  /// Black on white with solid lines, for poor light or poor eyesight.
  static ThemeData highContrast() => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF5C1F00),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFFFE1CC),
      onPrimaryContainer: Colors.black,
      secondary: Color(0xFF263000),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE6ECC4),
      onSecondaryContainer: Colors.black,
      tertiary: Color(0xFF6B2E00),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFFFE3C2),
      onTertiaryContainer: Colors.black,
      error: Color(0xFF9B0000),
      onError: Colors.white,
      errorContainer: Color(0xFFFFE0E0),
      onErrorContainer: Color(0xFF5E0000),
      surface: Colors.white,
      onSurface: Colors.black,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: Color(0xFFF4F4F4),
      surfaceContainerHigh: Color(0xFFEAEAEA),
      surfaceContainerHighest: Color(0xFFDDDDDD),
      onSurfaceVariant: Color(0xFF222222),
      outline: Colors.black,
      outlineVariant: Color(0xFF444444),
    ),
    background: Colors.white,
    look: NahumLook.contrast,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color background,
    required NahumLook look,
  }) {
    const body = NahumFonts.body;
    const pkg = NahumFonts.package;
    TextStyle display(double size) => TextStyle(
      fontFamily: 'packages/$pkg/${NahumFonts.display}',
      fontFamilyFallback: NahumFonts.displayFallback,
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
      extensions: [look],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: display(22),
        titleSpacing: NahumSpace.sm,
      ),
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
        labelStyle: text.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (s) =>
                s.contains(WidgetState.selected)
                    ? scheme.onPrimary
                    : scheme.onSurface,
          ),
        ),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        checkmarkColor: scheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected)
                  ? scheme.primary
                  : scheme.surfaceContainerLowest,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected)
                  ? scheme.onPrimary
                  : scheme.onSurfaceVariant,
        ),
        trackOutlineColor: WidgetStatePropertyAll(scheme.onSurfaceVariant),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        extendedTextStyle: text.labelLarge,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(scheme.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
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
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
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
