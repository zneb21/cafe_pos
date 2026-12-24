import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/features/menu_admin/item_editor_screen.dart';
import 'package:nahum_pos/features/queue/queue_dock.dart';
import 'package:nahum_pos/features/queue/queue_screen.dart';
import 'package:nahum_pos/features/register/menu_provider.dart';
import 'package:nahum_pos/features/register/register_screen.dart';
import 'package:nahum_pos/features/register/widgets/menu_browser.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'support.dart';

const _desktop = Size(1440, 900);

Finder _price(String of) => find.bySemanticsLabel(RegExp('^Add $of'));

Future<TestPos> _pump(WidgetTester tester, [Size size = _desktop]) async {
  final pos = TestPos();
  await pos.pump(tester, size);
  return pos;
}

Future<void> _sell(WidgetTester tester) async {
  await tester.tap(find.textContaining('Pay  ·'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Complete sale'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Next order'));
  await tester.pumpAndSettle();
}

void main() {
  group('the board', () {
    testWidgets('a price adds that size in one tap, and counts it', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(_price('Nahum Latte, Iced 12oz'));
      await tester.pumpAndSettle();
      expect(find.text('Pay  ·  ₱159.00'), findsOneWidget);
      await tester.tap(_price('Nahum Latte, Iced 12oz'));
      await tester.pumpAndSettle();
      expect(find.text('Pay  ·  ₱318.00'), findsOneWidget);
      expect(
        _price('Nahum Latte, Iced 12oz, ₱159.00, 2 on the order'),
        findsOneWidget,
      );
    });

    testWidgets('a hot drink and cash takes four taps', (tester) async {
      final pos = await _pump(tester);
      var taps = 0;
      Future<void> tap(Finder f) async {
        taps++;
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(_price('Nahum Latte, Hot 12oz'));
      await tap(find.text('Pay  ·  ₱175.00'));
      await tap(find.text('Complete sale'));
      await tap(find.text('Next order'));
      expect(taps, 4);
      final sold = (await pos.db.ordersOn(DateTime(2026, 12, 11))).single;
      expect(sold.lines.single.variant.name, 'Hot 12oz');
    });

    test('sizes line up iced before hot, big before small', () {
      MenuItem item(String id, List<String> sizes) => MenuItem(
        id: id,
        name: id,
        categoryId: 'c',
        variants: [
          for (final s in sizes)
            Variant(id: s, name: s, price: const Money.pesos(1)),
        ],
      );
      expect(
        sizeColumns([
          item('a', ['Iced 16oz', 'Hot 12oz']),
          item('b', ['Iced 16oz', 'Iced 12oz', 'Hot 12oz', 'Hot 8oz']),
        ]),
        ['Iced 16oz', 'Iced 12oz', 'Hot 12oz', 'Hot 8oz'],
      );
      expect(
        sizeColumns([
          item('a', ['1', '2', '3', '4', '5']),
        ]),
        isNull,
      );
    });

    testWidgets('favourites open first, under Quick picks', (tester) async {
      final pos = await _pump(tester);
      await tester.tap(find.text('Pasta'));
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Italian Carbonara'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to favourites'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(pos.app());
      await tester.pumpAndSettle();
      expect(find.text('Favourites'), findsOneWidget);
      await tester.tap(_price('Italian Carbonara'));
      await tester.pumpAndSettle();
      expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);
    });

    testWidgets('changing an item keeps it a favourite', (tester) async {
      final pos = await _pump(tester);
      final menu = MenuCatalog.fromJson(
        jsonDecode(await bundledMenuJson()) as Map<String, Object?>,
      );
      final latte = menu.items.firstWhere((i) => i.name == 'Nahum Latte');
      await pos.db.saveMenuJson(
        jsonEncode(menu.withItem(latte.copyWith(favourite: true)).toJson()),
        pos.now,
      );
      await tester.pumpWidget(pos.app());
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(RegisterScreen)),
      );
      final item = container.read(menuProvider).value!.item(latte.id)!;
      expect(item.favourite, isTrue);
      Navigator.of(tester.element(find.byType(RegisterScreen))).push(
        MaterialPageRoute<void>(builder: (_) => ItemEditorScreen(item: item)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        container.read(menuProvider).value!.item(latte.id)!.favourite,
        isTrue,
      );
    });

    testWidgets('the last order can be made again', (tester) async {
      await _pump(tester);
      expect(find.textContaining('Same as order'), findsNothing);
      await tester.tap(_price('Dark Mocha, Iced 16oz'));
      await tester.pumpAndSettle();
      await _sell(tester);
      await tester.tap(find.text('Same as order #1'));
      await tester.pumpAndSettle();
      expect(find.text('Pay  ·  ₱175.00'), findsOneWidget);
    });
  });

  group('the slip', () {
    testWidgets('tapping a line changes its size, extras and note', (
      tester,
    ) async {
      final pos = await _pump(tester);
      await tester.tap(_price('Nahum Latte, Iced 16oz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Iced 16oz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Less ice'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Note (optional)'),
        'extra napkins',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save  ·  ₱175.00'));
      await tester.pumpAndSettle();
      expect(find.text('Iced 16oz · Less ice'), findsOneWidget);
      expect(find.text('“extra napkins”'), findsOneWidget);
      await _sell(tester);
      final line = (await pos.db.ordersOn(
        DateTime(2026, 12, 11),
      )).single.lines.single;
      expect(line.note, 'extra napkins');
      expect(line.modifiers.single.name, 'Less ice');
    });

    testWidgets('choosing a hot size drops the ice choice', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Nahum Latte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No ice'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Hot 12oz, ₱175.00'));
      await tester.pumpAndSettle();
      expect(find.text('No ice'), findsNothing);
      await tester.tap(find.text('Add  ·  ₱175.00'));
      await tester.pumpAndSettle();
      expect(find.text('Hot 12oz'), findsOneWidget);
    });

    testWidgets('swiping a line removes it, and undo brings it back', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(_price('Coco Latte, Iced 16oz'));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Iced 16oz'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Add items to start'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Pay  ·  ₱159.00'), findsOneWidget);
    });
  });

  testWidgets('the queue can stay beside the menu, and is remembered', (
    tester,
  ) async {
    final pos = await _pump(tester);
    await tester.tap(find.byIcon(Icons.coffee_maker_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep beside the menu'));
    await tester.pumpAndSettle();
    expect(find.byType(QueueScreen), findsNothing);
    expect(find.byType(QueueDock), findsOneWidget);

    await tester.tap(_price('Nahum Latte, Iced 16oz'));
    await tester.pumpAndSettle();
    await _sell(tester);
    await tester.tap(find.text('Start making'));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);

    await tester.pumpWidget(pos.app());
    await tester.pumpAndSettle();
    expect(find.byType(QueueDock), findsOneWidget);
    await tester.tap(find.byTooltip('Hide the queue'));
    await tester.pumpAndSettle();
    expect(find.byType(QueueDock), findsNothing);
  });

  testWidgets('keyboard: search, add the match, pay', (tester) async {
    final pos = await _pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(SearchBar), 'carbonara');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);
    // Enter inside the search box must not pay.
    expect(find.text('Amount due'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Amount due'), findsOneWidget);
    expect(await pos.db.ordersOn(DateTime(2026, 12, 11)), isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Order #1 paid'), findsOneWidget);
  });

  testWidgets('the look can be chosen, and is remembered', (tester) async {
    final pos = await _pump(tester);
    NahumLook look() =>
        NahumLook.of(tester.element(find.byType(RegisterScreen)));
    expect(look(), NahumLook.paper);
    await pos.db.setState('device.look', 'night');
    await tester.pumpWidget(pos.app());
    await tester.pumpAndSettle();
    expect(look(), NahumLook.chalk);
    await pos.db.setState('device.look', 'contrast');
    await tester.pumpWidget(pos.app());
    await tester.pumpAndSettle();
    expect(look(), NahumLook.contrast);
  });

  for (final (name, size) in const [
    ('phone', Size(390, 844)),
    ('desktop', _desktop),
  ]) {
    testWidgets('$name: controls are labelled and big enough to tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, size);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('$name: text at double size still fits', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(tester, size);
      await tester.tap(_price('Nahum Latte, Iced 16oz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nahum Latte').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
