import 'dart:convert';

import 'catalog.dart';
import 'menu.dart';
import 'money.dart';
import 'order_line.dart';
import 'payment.dart';

/// Foodpanda, GrabFood and the like: higher prices, a commission, and
/// money that arrives later.
final class DeliveryApp {
  const DeliveryApp({
    required this.name,
    this.enabled = false,
    this.markup = 0,
    this.commission = 0,
  });

  /// Copied onto each order, so the order still says where it came from if
  /// the app is later removed.
  final String name;
  final bool enabled;

  /// Added to menu prices, in basis points (2500 = 25%).
  final int markup;

  /// What the app keeps, in basis points.
  final int commission;

  /// The first two riders at the door in Iloilo. Off until the owner sets
  /// their prices.
  static const defaults = [
    DeliveryApp(name: 'Foodpanda'),
    DeliveryApp(name: 'GrabFood'),
  ];

  /// Paid through the app: not cash, and sent to the café later.
  PaymentMethod get method => PaymentMethod(
    id: 'app:${name.toLowerCase()}',
    name: name,
    kind: PaymentKind.other,
    feeBasisPoints: commission,
  );

  /// [price] in this app, to the whole peso.
  Money priceOf(Money price) =>
      markup == 0
          ? price
          : Money(
            ((price.centavos * (10000 + markup)) / 1000000).round() * 100,
          );

  /// The whole menu at this app's prices.
  MenuCatalog onMenu(MenuCatalog menu) => MenuCatalog(
    categories: [
      for (final c in menu.categories)
        c.copyWith(
          items: [
            for (final i in c.items)
              i.copyWith(
                variants: [
                  for (final v in i.variants)
                    Variant(
                      id: v.id,
                      name: v.name,
                      price: priceOf(v.price),
                      soldOut: v.soldOut,
                    ),
                ],
              ),
          ],
        ),
    ],
    modifierGroups: {
      for (final MapEntry(key: id, value: g) in menu.modifierGroups.entries)
        id: ModifierGroup(
          id: g.id,
          name: g.name,
          minSelected: g.minSelected,
          maxSelected: g.maxSelected,
          icedOnly: g.icedOnly,
          modifiers: [
            for (final m in g.modifiers)
              Modifier(
                id: m.id,
                name: m.name,
                price: priceOf(m.price),
                soldOut: m.soldOut,
              ),
          ],
        ),
    },
  );

  DeliveryApp copyWith({bool? enabled, int? markup, int? commission}) =>
      DeliveryApp(
        name: name,
        enabled: enabled ?? this.enabled,
        markup: markup ?? this.markup,
        commission: commission ?? this.commission,
      );

  static String encode(List<DeliveryApp> apps) => jsonEncode([
    for (final a in apps)
      {
        'name': a.name,
        'on': a.enabled,
        'markup': a.markup,
        'commission': a.commission,
      },
  ]);

  static List<DeliveryApp> decode(String text) => [
    for (final a in (jsonDecode(text) as List).cast<Map<String, Object?>>())
      DeliveryApp(
        name: a['name']! as String,
        enabled: a['on']! as bool,
        markup: a['markup']! as int,
        commission: a['commission']! as int,
      ),
  ];
}

/// [line] at the prices on [menu], for an order that changes from the
/// counter to a delivery app or back. Something no longer on the menu keeps
/// its price.
OrderLine repriced(OrderLine line, MenuCatalog menu) {
  final item = menu.item(line.item.id);
  final variant =
      item?.variants.where((v) => v.id == line.variant.id).firstOrNull;
  if (item == null || variant == null) return line;
  final prices = {
    for (final g in menu.modifierGroups.values)
      for (final m in g.modifiers) m.id: m.price,
  };
  return OrderLine(
    item: item,
    variant: variant,
    modifiers: [
      for (final m in line.modifiers)
        Modifier(id: m.id, name: m.name, price: prices[m.id] ?? m.price),
    ],
    quantity: line.quantity,
    note: line.note,
  );
}
