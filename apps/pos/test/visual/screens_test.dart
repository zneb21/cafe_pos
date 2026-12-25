// Pictures of the key screens, compared with the ones kept in goldens/.
// After a deliberate change of look, renew them with
//   flutter test --update-goldens test/visual/screens_test.dart
// Fonts are drawn a little differently on each system, so these run on
// Windows only, where they were made.
@TestOn('windows')
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_pos/app.dart';

import '../support.dart';
import 'camera.dart';

void main() {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final (look, hour) in const [('day', 14), ('night', 22)]) {
      testWidgets('register, $name, $look', (tester) async {
        await tester.runAsync(loadRealFonts);
        final pos = TestPos(now: DateTime(2026, 12, 11, hour));
        await pos.pump(tester, size);
        for (final price in ['Iced 16oz', 'Iced 16oz', 'Hot 12oz']) {
          await tester.tap(
            find.bySemanticsLabel(RegExp('^Add Nahum Latte, $price')),
          );
        }
        await developImages(tester);
        await expectLater(
          find.byType(NahumPosApp),
          matchesGoldenFile('goldens/register_${name}_$look.png'),
        );
      });
    }
  }

  for (final name in ['phone', 'desktop']) {
    testWidgets('drink builder, $name', (tester) async {
      await tester.runAsync(loadRealFonts);
      await TestPos().pump(tester, sizes[name]!);
      await tester.tap(find.text('Dark Mocha'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Extra ice'));
      await developImages(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/builder_$name.png'),
      );
    });
  }

  for (final name in ['phone', 'tablet_landscape']) {
    testWidgets('passcode, $name', (tester) async {
      await tester.runAsync(loadRealFonts);
      await TestPos().pump(tester, sizes[name]!);
      await tester.tap(find.byTooltip('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lock'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('digit-1')));
      await tester.tap(find.byKey(const ValueKey('digit-2')));
      await tester.pumpAndSettle();
      await developImages(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/passcode_$name.png'),
      );
    });
  }

  testWidgets('first password, phone', (tester) async {
    await tester.runAsync(loadRealFonts);
    await TestPos(
      signedIn: null,
      openDay: false,
      setupDone: false,
    ).pump(tester, sizes['phone']!);
    await developImages(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/first_password_phone.png'),
    );
  });
}
