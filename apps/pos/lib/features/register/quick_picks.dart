import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';

/// Ids of what sells most around this time of day, from this device's own
/// last four weeks. Empty until there is enough history.
final popularNowProvider = FutureProvider<List<String>>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(databaseProvider)
      .popularAround(now, since: now.subtract(const Duration(days: 28)));
});

/// The order made last, to make the same again.
final lastOrderProvider = FutureProvider<Order?>(
  (ref) => ref.watch(databaseProvider).lastOrder(),
);

/// The register's first page: what the owner starred, then what is popular
/// at this hour. Either may be empty.
final class QuickPicks {
  const QuickPicks({this.favourites = const [], this.popular = const []});

  /// Chosen like a category, but it is not one.
  static const id = '_quick';

  final List<MenuItem> favourites;
  final List<MenuItem> popular;

  bool get isEmpty => favourites.isEmpty && popular.isEmpty;
}

/// Works out the page from the menu on screen. Not a provider of its own:
/// one that follows another pauses with a covered screen and then wakes up
/// in the middle of a build.
QuickPicks quickPicks(WidgetRef ref, MenuCatalog menu) => QuickPicks(
  favourites: [
    for (final i in menu.items)
      if (i.favourite) i,
  ],
  popular: [
    for (final id in ref.watch(popularNowProvider).value ?? const <String>[])
      ?switch (menu.item(id)) {
        final i? when i.canSell && !i.favourite => i,
        _ => null,
      },
  ],
);

/// [order]'s lines as today's menu sells them: current prices, leaving out
/// what is sold out or gone. Notes were for that customer, so they stay out.
List<OrderLine> sameAgain(Order order, MenuCatalog menu) => [
  for (final l in order.lines) ?todaysLine(l, menu),
];

/// [line] as today's menu sells it, or null if it is not on sale. The note
/// is left out unless [withNote].
OrderLine? todaysLine(
  OrderLine line,
  MenuCatalog menu, {
  bool withNote = false,
}) {
  final item = menu.item(line.item.id);
  if (item == null || !item.canSell) return null;
  final variant = item.variants
      .where((v) => v.id == line.variant.id && !v.soldOut)
      .firstOrNull;
  if (variant == null) return null;
  return OrderLine(
    item: item,
    variant: variant,
    modifiers: todaysModifiers(line, menu.groupsFor(item)),
    quantity: line.quantity,
    note: withNote ? line.note : null,
  );
}

/// The extras on [line] that [groups] still offers.
List<Modifier> todaysModifiers(OrderLine line, List<ModifierGroup> groups) {
  final chosen = {for (final m in line.modifiers) m.id};
  return [
    for (final g in groups)
      for (final m in g.modifiers)
        if (chosen.contains(m.id) && !m.soldOut) m,
  ];
}
