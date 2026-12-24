import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_ui/nahum_ui.dart';

double _ratio(Color text, Color behind) {
  final a = Color.alphaBlend(text, behind).computeLuminance();
  final b = behind.computeLuminance();
  return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
}

void main() {
  final themes = {
    'Paper': NahumTheme.paper(),
    'Night Shift': NahumTheme.nightShift(),
    'High contrast': NahumTheme.highContrast(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    test('$name: every text colour meets WCAG AA', () {
      final s = theme.colorScheme;
      final look = theme.extension<NahumLook>()!;
      final page = theme.scaffoldBackgroundColor;
      final least = name == 'High contrast' ? 7.0 : 4.5;
      final pairs = <String, (Color, Color)>{
        'text on page': (s.onSurface, page),
        'text on card': (s.onSurface, s.surface),
        'quiet text on page': (s.onSurfaceVariant, page),
        'quiet text on card': (s.onSurfaceVariant, s.surface),
        'links on page': (s.primary, page),
        'links on card': (s.primary, s.surface),
        'links on slip': (s.primary, look.slip),
        'main button': (s.onPrimary, s.primary),
        'secondary': (s.onSecondary, s.secondary),
        'secondary container': (s.onSecondaryContainer, s.secondaryContainer),
        'tertiary on card': (s.tertiary, s.surface),
        'tertiary container': (s.onTertiaryContainer, s.tertiaryContainer),
        'errors on page': (s.error, page),
        'errors on card': (s.error, s.surface),
        'error container': (s.onErrorContainer, s.errorContainer),
        'board names': (look.boardInk, look.board),
        'prices': (look.priceInk, look.price),
        'text on slip': (s.onSurface, look.slip),
        'change to give': (look.good, s.surface),
        'sign': (look.signInk, look.sign.a == 0 ? look.board : look.sign),
      };
      for (final MapEntry(:key, value: (text, behind)) in pairs.entries) {
        expect(_ratio(text, behind), greaterThanOrEqualTo(least), reason: key);
      }
    });
  }

  testWidgets('a cup draws at every size and with everything on it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NahumTheme.paper(),
        home: Row(
          children: [
            for (final hot in [false, true])
              for (final scale in [0.5, 1.0])
                CupPicture(
                  CupLook.forDrink(
                    'Dirty Matcha',
                    hot: hot,
                    scale: scale,
                    ice: 3,
                    cream: true,
                    pearls: true,
                    shot: true,
                    biscuit: true,
                  ),
                ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
