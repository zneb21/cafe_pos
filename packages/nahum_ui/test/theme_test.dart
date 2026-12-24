import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_ui/nahum_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('Paper', NahumTheme.paper()),
    ('Night Shift', NahumTheme.nightShift()),
  ]) {
    group(name, () {
      final s = theme.colorScheme;

      test('text meets WCAG AA contrast on every surface', () {
        expect(_contrast(s.onSurface, s.surface), greaterThanOrEqualTo(4.5));
        expect(
          _contrast(s.onSurface, theme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(4.5),
        );
        expect(_contrast(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
        expect(
          _contrast(s.onSurfaceVariant, s.surface),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('buttons are at least the minimum tap size', () {
        final min = theme.filledButtonTheme.style!.minimumSize!.resolve({})!;
        expect(min.height, greaterThanOrEqualTo(NahumTargets.min));
      });

      test('uses the brand fonts', () {
        expect(theme.textTheme.displayLarge!.fontFamily, contains('Cubano'));
        expect(theme.textTheme.bodyMedium!.fontFamily, contains('Poppins'));
      });

      test('the peso sign comes from Nahum Peso first', () {
        for (final style in [
          theme.textTheme.bodyMedium!,
          theme.textTheme.displayLarge!,
          theme.textTheme.labelLarge!,
        ]) {
          expect(
            style.fontFamilyFallback!.first,
            startsWith('packages/nahum_ui/NahumPeso'),
          );
        }
      });
    });
  }

  testWidgets('Pressable calls onTap and is disabled without it', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            Pressable(onTap: () => taps++, child: const Text('Pay')),
            const Pressable(child: Text('Off')),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Pay'));
    await tester.tap(find.text('Off'));
    expect(taps, 1);
  });
}
