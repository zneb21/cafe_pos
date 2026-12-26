// Photographs every screen for looking at, not a test of its own. Run with
//   flutter test test/visual/tour.dart --dart-define=SHOTS=<folder>
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'package:nahum_pos/features/register/menu_provider.dart';

import '../history_data.dart';
import '../service_data.dart';
import '../stock_data.dart';
import '../support.dart';
import 'camera.dart';

const _shots = String.fromEnvironment('SHOTS', defaultValue: 'build/shots');
const _only = String.fromEnvironment('ONLY');
const _size = String.fromEnvironment('SIZE');

/// Text size as set on the device: 1 is normal, 2 is the largest we support.
const _text = int.fromEnvironment('TEXT', defaultValue: 100);

Future<void> _menu(WidgetTester tester, String entry) async {
  await tester.tap(find.text('More'));
  await tester.pumpAndSettle();
  // The panel is on top of a category with the same name.
  final item = find.text(entry).last;
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

Future<void> _recipes(WidgetTester tester) async {
  await _menu(tester, 'Stock');
  final words = find.text('Recipes and costs');
  await tester.tap(
    words.evaluate().isEmpty ? find.byTooltip('Recipes and costs') : words,
  );
  await tester.pumpAndSettle();
}

/// A shift with some life in it.
Future<void> _shift(TestPos pos) async {
  final at = pos.now;
  await fillStock(pos);
  await fillHistory(pos.db);
  await fillService(pos);
  final menu = MenuCatalog.fromJson(
    jsonDecode(await bundledMenuJson()) as Map<String, Object?>,
  ).items.toList();
  OrderLine line(int i, {int n = 1}) =>
      OrderLine(item: menu[i], variant: menu[i].variants.first, quantity: n);
  for (var i = 0; i < 9; i++) {
    var o = Order(
      id: 'o$i',
      number: i + 1,
      createdAt: at.subtract(Duration(minutes: 200 - i * 21)),
      lines: [
        line(i * 3),
        line(i * 5 + 1, n: 1 + i % 2),
      ],
      customerName:
          ['Ana', 'Miguel', 'Tita Baby', null][i % 4] ??
          (i == 3 ? 'Jun' : null),
      staffId: 'owner',
      payLater: i == 2 ? PayLater.tab : null,
    );
    if (i != 2) {
      o = o.pay(
        paymentId: 'p$i',
        method: i.isEven ? PaymentMethod.cash : PaymentMethod.gcash,
        tendered: o.total,
        at: o.createdAt,
      );
    }
    await pos.db.saveOrder(o);
    if (i < 6) await pos.db.setPrepStage('o$i', PrepStage.done, at);
    if (i == 6) await pos.db.setPrepStage('o$i', PrepStage.ready, at);
    if (i == 7) await pos.db.setPrepStage('o$i', PrepStage.making, at);
  }
}

void main() {
  final shots = <String, Future<void> Function(WidgetTester, TestPos)>{
    'register': (t, p) async {},
    'order': (t, p) async => _fill(t),
    'dock': (t, p) async {
      await p.db.setState('device.queueDocked', 'yes');
      await t.pumpWidget(p.app());
      await t.pumpAndSettle();
      await _fill(t);
    },
    'builder': (t, p) async {
      await _pick(t, 'Nahum Latte');
      for (final m in ['Less ice', 'Whipped cream  +₱40']) {
        await t.ensureVisible(find.text(m));
        await t.tap(find.text(m));
      }
      await t.pumpAndSettle();
    },
    'pay': (t, p) async {
      await _fill(t);
      final pay = find.textContaining('Pay  ·');
      if (pay.evaluate().isEmpty) {
        await t.tap(find.textContaining('View order'));
        await t.pumpAndSettle();
      }
      await t.tap(find.textContaining('Pay  ·').first);
      await t.pumpAndSettle();
    },
    for (final m in const [
      'Tables',
      'Orders',
      'Money',
      'Unpaid orders',
      'Reports',
      'Expenses',
      'Activity',
      'Staff',
      'Settings',
      'Backups',
      'Close the day',
    ])
      m.toLowerCase().replaceAll(' ', '_'): (t, p) => _menu(t, m),
    'lock': (t, p) => _menu(t, 'Lock'),
    'stock': (t, p) => _menu(t, 'Stock'),
    'discount': (t, p) async {
      await _fill(t);
      final view = find.textContaining('View order');
      if (view.evaluate().isNotEmpty) {
        await t.tap(view);
        await t.pumpAndSettle();
      }
      await t.tap(find.text('Discount'));
      await t.pumpAndSettle();
    },
    for (final (name, tooltip, entry) in const [
      ('stock_use', 'More', 'Where it went'),
      ('suppliers', 'More', 'Suppliers'),
    ])
      name: (t, p) async {
        await _menu(t, 'Stock');
        await t.tap(find.byTooltip(tooltip));
        await t.pumpAndSettle();
        await t.tap(find.text(entry));
        await t.pumpAndSettle();
      },
    for (final (name, button) in const [
      ('receive', 'Receive a delivery'),
      ('count', 'Count'),
      ('throw_away', 'Throw away'),
      ('batch', 'Make a batch'),
      ('shopping', 'Shopping list'),
      ('ingredient', 'Coffee beans'),
    ])
      name: (t, p) async {
        await _menu(t, 'Stock');
        await t.scrollUntilVisible(
          find.text(button),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await t.tap(find.text(button).first);
        await t.pumpAndSettle();
      },
    'recipes': (t, p) => _recipes(t),
    'recipe': (t, p) async {
      await _recipes(t);
      await t.scrollUntilVisible(
        find.text('Nahum Latte'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await t.tap(find.text('Nahum Latte'));
      await t.pumpAndSettle();
    },
    'addon_recipe': (t, p) async {
      await _recipes(t);
      await t.tap(find.text('Add-ons'));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Oat milk'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await t.tap(find.text('Oat milk'));
      await t.pumpAndSettle();
    },
    'more': (t, p) async {
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
    },
    'regular': (t, p) async {
      await _fill(t);
      final view = find.textContaining('View order');
      if (view.evaluate().isNotEmpty) {
        await t.tap(view);
        await t.pumpAndSettle();
      }
      await t.tap(find.text('Add name'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'an');
      await t.pumpAndSettle();
      await t.tap(find.text('Ana Test').last);
      await t.pumpAndSettle();
    },
    'pay_credit': (t, p) async {
      final c = (await p.db.customerCard('ana'))!.customer;
      await p.db.addCredit(
        c,
        HeldMove(
          id: 'cr',
          heldId: 'crh',
          at: p.now,
          amount: const Money.pesos(200),
          method: PaymentMethod.cash,
        ),
      );
      final order = Order(
        id: 'due',
        number: 99,
        createdAt: p.now,
        lines: [(await p.db.order('o0'))!.lines.first],
        customerId: 'ana',
        payLater: PayLater.account,
        customerName: 'Ana Test',
      );
      await p.db.saveOrder(order);
      await t.pumpWidget(p.app());
      await t.pumpAndSettle();
      await _menu(t, 'Customers');
      await t.tap(find.text('Ana Test'));
      await t.pumpAndSettle();
    },
    'customers': (t, p) => _menu(t, 'Customers'),
    'new_customer': (t, p) async {
      await _menu(t, 'Customers');
      await t.tap(find.text('Add a regular'));
      await t.pumpAndSettle();
    },
    'vouchers': (t, p) async {
      await _menu(t, 'Customers');
      final words = find.text('Gift vouchers');
      await t.tap(
        words.evaluate().isEmpty ? find.byTooltip('Gift vouchers') : words,
      );
      await t.pumpAndSettle();
    },
    'cakes': (t, p) => _menu(t, 'Cakes'),
    'new_cake': (t, p) async {
      await _menu(t, 'Cakes');
      await t.tap(find.text('Take a cake order'));
      await t.pumpAndSettle();
    },
    'cake_pay': (t, p) async {
      await _menu(t, 'Cakes');
      await t.tap(find.text('Pick up').first);
      await t.pumpAndSettle();
    },
    'shelf': (t, p) => _menu(t, 'Beans & books'),
    'hours': (t, p) async {
      await _menu(t, 'Time clock');
      await t.tap(find.text('Last 7 days'));
      await t.pumpAndSettle();
    },
    'service_settings': (t, p) async {
      await _menu(t, 'Settings');
      await t.scrollUntilVisible(
        find.text('Delivery apps'),
        300,
        scrollable: find.byType(Scrollable).at(1),
      );
    },
    'help': (t, p) => _menu(t, 'Help'),
    'help_topic': (t, p) async {
      await _menu(t, 'Help');
      await t.enterText(find.byType(TextField), 'senior');
      await t.pumpAndSettle();
      await t.tap(find.text('Give a senior or PWD discount'));
      await t.pumpAndSettle();
    },
    'tour': (t, p) async {
      await _menu(t, 'Help');
      await _show(t, 'Take the short tour');
      await t.tap(find.text('Take the short tour'));
      await t.pumpAndSettle();
    },
    'practice': (t, p) async {
      await _menu(t, 'Help');
      await _show(t, 'Practise');
      await t.tap(find.text('Practise'));
      await t.pumpAndSettle();
      await _fill(t);
    },
    'open_day': (t, p) async {
      p.now = p.now.add(const Duration(days: 1));
      await p.db.closeDay(
        DateTime(2026, 12, 11),
        counted: const Money.pesos(1000),
      );
      await t.pumpWidget(p.app());
      await t.pumpAndSettle();
    },
    'reports_month': (t, p) => _month(t),
    'heat': (t, p) async {
      await _month(t);
      await _show(t, 'When people come');
    },
    'story': (t, p) => _menu(t, 'Story'),
    'story_month': (t, p) async {
      await _menu(t, 'Story');
      await t.tap(find.text('Month'));
      await t.pumpAndSettle();
    },
    'counts': (t, p) async {
      await _menu(t, 'Money');
      await _show(t, 'Past counts');
      await t.tap(find.text('Past counts'));
      await t.pumpAndSettle();
    },
    'pieces': (t, p) async {
      await _menu(t, 'Close the day');
      await _show(t, 'Keep the rest as unpaid');
      await t.tap(find.text('Keep the rest as unpaid'));
      await t.pumpAndSettle();
      for (
        var i = 0;
        i < 2 && find.text('Count bills and coins').evaluate().isEmpty;
        i++
      ) {
        final next = find.textContaining(RegExp('^Next'));
        await t.ensureVisible(next.last);
        await t.tap(next.last);
        await t.pumpAndSettle();
      }
      await _show(t, 'Count bills and coins');
      await t.tap(find.text('Count bills and coins'));
      await t.pumpAndSettle();
    },
    'menu_admin': (t, p) => _menu(t, 'Menu & prices'),
    'item': (t, p) => _item(t),
    'item_low': (t, p) async {
      await _item(t);
      await _show(t, 'Only at some hours');
      await t.tap(find.text('Only at some hours'));
      await t.pumpAndSettle();
      await _show(t, 'None of these');
    },
    'plan': (t, p) async {
      await _item(t);
      await _show(t, 'Set new prices for later');
      await t.tap(find.text('Set new prices for later'));
      await t.pumpAndSettle();
    },
    'import': (t, p) async {
      p.files.next = (
        name: 'menu.csv',
        bytes: utf8.encode(
          'Category,Item,Size,Price\n'
          'Nahum House Blends,Nahum Latte,Iced 16oz,180\n'
          'Extras,Water,,25\nExtras,Ice,,free\n',
        ),
      );
      await _menu(t, 'Menu & prices');
      await t.tap(find.byTooltip('More'));
      await t.pumpAndSettle();
      await t.tap(find.text('Load a spreadsheet'));
      await t.pumpAndSettle();
    },
    'queue': (t, p) async {
      await t.tap(find.byIcon(Icons.coffee_maker_outlined));
      await t.pumpAndSettle();
    },
  };

  for (final MapEntry(key: sizeName, value: size) in sizes.entries) {
    if (_size.isNotEmpty && !_size.split(',').contains(sizeName)) continue;
    for (final night in [false, true]) {
      for (final MapEntry(key: name, value: open) in shots.entries) {
        if (_only.isNotEmpty && !_only.split(',').contains(name)) continue;
        testWidgets('$name $sizeName ${night ? 'night' : 'day'}', (t) async {
          await t.runAsync(loadRealFonts);
          final pos = TestPos(now: DateTime(2026, 12, 11, night ? 22 : 14, 40));
          await _shift(pos);
          t.platformDispatcher.textScaleFactorTestValue = _text / 100;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await pos.pump(t, size);
          await developImages(t);
          await open(t, pos);
          await photograph(
            t,
            File('$_shots/${name}_${sizeName}_${night ? 'night' : 'day'}.png'),
          );
        });
      }
    }
  }
}

Future<void> _show(WidgetTester t, String text) async {
  final f = find.text(text);
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).at(1),
    );
  }
  await t.ensureVisible(f.last);
  await t.pumpAndSettle();
}

Future<void> _month(WidgetTester t) async {
  await _menu(t, 'Reports');
  await _show(t, 'This month');
  await t.tap(find.text('This month'));
  await t.pumpAndSettle();
}

Future<void> _item(WidgetTester t) async {
  await _menu(t, 'Menu & prices');
  await t.tap(find.text('Nahum Latte').last);
  await t.pumpAndSettle();
}

Future<void> _pick(WidgetTester t, String name) async {
  final item = find.text(name);
  await t
      .scrollUntilVisible(
        item,
        300,
        scrollable: find
            .descendant(
              of: find.byWidgetPredicate(
                (w) => w is GridView || w is CustomScrollView || w is ListView,
              ),
              matching: find.byType(Scrollable),
            )
            .last,
      )
      .catchError((_) {});
  await t.tap(item.first);
  await t.pumpAndSettle();
}

Future<void> _fill(WidgetTester t) async {
  await t.tap(find.text('Nahum House Blends').first);
  await t.pumpAndSettle();
  await t.tap(find.bySemanticsLabel(RegExp('^Add Nahum Latte, Iced 16oz')));
  await t.tap(find.bySemanticsLabel(RegExp('^Add Nahum Latte, Iced 16oz')));
  await t.tap(find.bySemanticsLabel(RegExp('^Add Dark Mocha, Hot 12oz')));
  await t.pumpAndSettle();
}
