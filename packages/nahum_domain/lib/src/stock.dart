import 'catalog.dart';
import 'menu.dart';
import 'money.dart';
import 'order_line.dart';

/// How an ingredient is measured. Amounts are whole thousandths of the
/// unit (18.5 g is 18500), so stock always adds up exactly.
enum StockUnit {
  gram('g', 'kg'),
  milliliter('ml', 'L'),
  piece('pc', null);

  const StockUnit(this.symbol, this.bigSymbol);

  final String symbol;

  /// A thousand of the unit.
  final String? bigSymbol;

  /// One of the unit, in thousandths.
  static const one = 1000;

  /// "18.5 g", "1.2 L", "3 pcs". Never rounded.
  String format(int amount) {
    final big = bigSymbol;
    if (big != null && amount.abs() >= 1000 * one) {
      return '${_decimal(amount, 1000 * one)} $big';
    }
    final n = _decimal(amount, one);
    return '$n ${this == piece && n != '1' ? 'pcs' : symbol}';
  }

  /// Reads "250", "18.5 g", "1.5 kg" or "2 L". Null when it is not an
  /// amount of this unit, or is below zero.
  int? parse(String text) {
    final m = RegExp(
      r'^(\d*)(?:\.(\d*))?\s*([a-z]*)\.?$',
    ).firstMatch(text.trim().toLowerCase().replaceAll(',', ''));
    if (m == null || (m[1]!.isEmpty && (m[2] ?? '').isEmpty)) return null;
    final int each;
    switch (m[3]!) {
      case '':
        each = one;
      case 'pcs' when this == piece:
        each = one;
      case final s when s == symbol:
        each = one;
      case final s when s == bigSymbol?.toLowerCase():
        each = 1000 * one;
      default:
        return null;
    }
    final decimals = m[2] ?? '';
    // Keeps typed numbers inside what a whole number can hold exactly.
    if (m[1]!.length > 9 || decimals.length > 6) return null;
    final whole = int.parse(m[1]!.isEmpty ? '0' : m[1]!);
    final part = int.parse(decimals.padRight(6, '0'));
    return whole * each + (part * each / 1000000).round();
  }
}

String _decimal(int amount, int per) {
  final sign = amount < 0 ? '−' : '';
  final a = amount.abs();
  final digits = '$per'.length - 1;
  final part = '${a % per}'
      .padLeft(digits, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return '$sign${a ~/ per}${part.isEmpty ? '' : '.$part'}';
}

/// Someone the café buys from.
final class Supplier {
  const Supplier({required this.id, required this.name, this.contact = ''});

  final String id;
  final String name;

  /// A phone number or how to order.
  final String contact;
}

/// One thing used up by an order: beans, milk, a cup, a straw.
final class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.unit,
    this.packName = '',
    this.packSize,
    this.supplierId,
    this.lowAt,
    this.target,
    this.autoSoldOut = false,
    this.onHand = 0,
    this.cost,
    this.batch,
  });

  final String id;
  final String name;
  final StockUnit unit;

  /// How it is bought, e.g. "1 L carton" holding [packSize].
  final String packName;
  final int? packSize;
  final String? supplierId;

  /// Warn at or below this.
  final int? lowAt;

  /// How much to have after shopping.
  final int? target;

  /// The owner chose to stop selling what needs this when it runs out.
  final bool autoSoldOut;

  /// By the records. Can go below zero, because a wrong count must never
  /// stop a sale.
  final int onHand;

  /// Average price of a thousand units (a kilo, a litre, 1000 pieces), or
  /// null until it is known.
  final Money? cost;

  /// How it is made here, for cold brew or syrup.
  final BatchRecipe? batch;

  bool get isLow => lowAt != null && onHand <= lowAt!;

  /// What [amount] of it cost.
  Money? costOf(int amount) => cost?.scale(amount, 1000 * StockUnit.one);

  /// How much to buy to reach the target, in whole packs when it comes in
  /// packs. Zero when there is enough.
  int get toBuy {
    if (!isLow) return 0;
    final want = (target ?? lowAt!) - onHand;
    if (want <= 0) return 0;
    final pack = packSize;
    if (pack == null || pack <= 0) return want;
    return (want + pack - 1) ~/ pack * pack;
  }

  /// The average price after [amount] more arrives for [paid]. What is
  /// left on the shelf counts at its old price; a shelf below zero, or
  /// one with no price yet, does not count at all.
  Money costAfter(int amount, Money paid) {
    final old = cost;
    final left = old == null || onHand < 0 ? 0 : onHand;
    final value = old?.scale(left, 1000 * StockUnit.one) ?? Money.zero;
    return (value + paid).scale(1000 * StockUnit.one, left + amount);
  }

  Ingredient copyWith({int? onHand, Money? cost}) => Ingredient(
    id: id,
    name: name,
    unit: unit,
    packName: packName,
    packSize: packSize,
    supplierId: supplierId,
    lowAt: lowAt,
    target: target,
    autoSoldOut: autoSoldOut,
    onHand: onHand ?? this.onHand,
    cost: cost ?? this.cost,
    batch: batch,
  );
}

/// [amount] of an ingredient.
final class RecipePart {
  const RecipePart(this.ingredientId, this.amount);

  final String ingredientId;
  final int amount;
}

/// Something prepared ahead: what goes in, and how much comes out.
final class BatchRecipe {
  const BatchRecipe({required this.makes, required this.parts});

  final int makes;
  final List<RecipePart> parts;
}

/// What an add-on does to the recipe it is added to.
sealed class AddOnPart {
  const AddOnPart();
}

/// Uses [amount] more of an ingredient, e.g. an extra shot.
final class AddsPart extends AddOnPart {
  const AddsPart(this.ingredientId, this.amount);

  final String ingredientId;
  final int amount;
}

/// Uses [percent] as much of [to] in place of all of [from]. Oat milk is
/// milk → oat milk at 100%; "Less ice" is ice → ice at 50%.
final class SwapsPart extends AddOnPart {
  const SwapsPart({required this.from, required this.to, this.percent = 100});

  final String from;
  final String to;
  final int percent;
}

/// Which size of which item a recipe is for.
typedef RecipeKey = ({String itemId, String variantId});

/// Every recipe and price, to work out what an order uses and costs.
/// Works partly filled in: whatever is missing is simply not known.
final class RecipeBook {
  const RecipeBook({
    this.ingredients = const {},
    this.recipes = const {},
    this.addOns = const {},
  });

  final Map<String, Ingredient> ingredients;
  final Map<RecipeKey, List<RecipePart>> recipes;

  /// Add-on id → what it does.
  final Map<String, List<AddOnPart>> addOns;

  bool hasRecipe(String itemId, String variantId) =>
      recipes[(itemId: itemId, variantId: variantId)]?.isNotEmpty ?? false;

  /// What [line] uses, for its whole quantity. Empty with no recipe.
  Map<String, int> usage(OrderLine line) {
    final used = <String, int>{};
    void add(String id, int amount) {
      if (amount != 0) used[id] = (used[id] ?? 0) + amount;
    }

    for (final p
        in recipes[(itemId: line.item.id, variantId: line.variant.id)] ??
            const <RecipePart>[]) {
      add(p.ingredientId, p.amount);
    }
    final parts = [for (final m in line.modifiers) ...?addOns[m.id]];
    // Swaps first: an extra splash of milk is on top, not swapped away.
    for (final s in parts.whereType<SwapsPart>()) {
      final amount = used.remove(s.from);
      if (amount != null) add(s.to, (amount * s.percent / 100).round());
    }
    for (final a in parts.whereType<AddsPart>()) {
      add(a.ingredientId, a.amount);
    }
    return {
      for (final e in used.entries)
        if (e.value != 0) e.key: e.value * line.quantity,
    };
  }

  /// What [usage] costs, or null when a price is missing.
  Money? costOf(Map<String, int> usage) {
    var total = Money.zero;
    for (final MapEntry(:key, :value) in usage.entries) {
      final cost = ingredients[key]?.costOf(value);
      if (cost == null) return null;
      total += cost;
    }
    return total;
  }

  /// What [line] costs to make, or null when that is not fully known: no
  /// recipe, a missing price, or a paid add-on nobody has described.
  Money? costOfLine(OrderLine line) {
    if (!hasRecipe(line.item.id, line.variant.id)) return null;
    for (final m in line.modifiers) {
      if (m.price > Money.zero && (addOns[m.id]?.isEmpty ?? true)) return null;
    }
    return costOf(usage(line));
  }

  /// True when something the owner marked "stop selling" is too low to
  /// make one more.
  bool isOut(String itemId, String variantId) =>
      (recipes[(itemId: itemId, variantId: variantId)] ?? const []).any(
        (p) => _ranOut(p.ingredientId, p.amount),
      );

  bool _isAddOnOut(String modifierId) => (addOns[modifierId] ?? const []).any(
    (p) => switch (p) {
      AddsPart() => _ranOut(p.ingredientId, p.amount),
      SwapsPart() => p.percent > 0 && _ranOut(p.to, 1),
    },
  );

  bool _ranOut(String id, int needed) {
    final i = ingredients[id];
    return i != null && i.autoSoldOut && i.onHand < needed;
  }

  /// [menu] with sizes and add-ons that ran out marked sold out, for the
  /// register. Never save this one: stock decides it afresh each time.
  MenuCatalog asSold(MenuCatalog menu) {
    if (!ingredients.values.any((i) => i.autoSoldOut)) return menu;
    return MenuCatalog(
      categories: [
        for (final c in menu.categories)
          c.copyWith(
            items: [
              for (final i in c.items)
                if (i.variants.any((v) => isOut(i.id, v.id)))
                  i.copyWith(
                    variants: [
                      for (final v in i.variants)
                        Variant(
                          id: v.id,
                          name: v.name,
                          price: v.price,
                          soldOut: isOut(i.id, v.id),
                        ),
                    ],
                  )
                else
                  i,
            ],
          ),
      ],
      modifierGroups: {
        for (final MapEntry(key: id, value: g) in menu.modifierGroups.entries)
          id:
              g.modifiers.any((m) => _isAddOnOut(m.id))
                  ? ModifierGroup(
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
                          price: m.price,
                          soldOut: _isAddOnOut(m.id),
                        ),
                    ],
                  )
                  : g,
      },
    );
  }
}

/// Why stock went up or down.
enum StockMovementKind {
  opening('Starting stock'),
  delivery('Delivery'),
  sale('Sold'),
  returned('Taken off an order'),
  waste('Thrown away'),
  count('Count'),
  batchMade('Batch made'),
  batchUsed('Used in a batch');

  const StockMovementKind(this.label);
  final String label;
}

/// One change to an ingredient's stock. Sales are kept as one line a day.
final class StockMovement {
  const StockMovement({
    required this.at,
    required this.ingredientId,
    required this.kind,
    required this.amount,
    required this.value,
    this.reason,
    this.staffId,
  });

  final DateTime at;
  final String ingredientId;
  final StockMovementKind kind;

  /// More than zero when stock went up.
  final int amount;

  /// What that amount was worth. Zero while the price is not known.
  final Money value;
  final String? reason;
  final String? staffId;
}

/// One ingredient on a delivery: [amount] in all, for [paid] in all.
final class DeliveryLine {
  DeliveryLine({
    required this.ingredientId,
    required this.amount,
    required this.paid,
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be more than zero');
    }
    if (paid < Money.zero) {
      throw ArgumentError.value(paid, 'paid', 'must not be below zero');
    }
  }

  final String ingredientId;
  final int amount;
  final Money paid;
}

/// What was paid for an ingredient on one delivery.
final class PricePoint {
  const PricePoint({
    required this.at,
    required this.amount,
    required this.paid,
    this.supplier,
  });

  final DateTime at;
  final int amount;
  final Money paid;
  final String? supplier;

  /// The price of a thousand units, to compare deliveries.
  Money get cost => paid.scale(1000 * StockUnit.one, amount);
}

/// Where one ingredient went over some days. [opening] and everything
/// that happened add up to [closing].
final class IngredientUse {
  IngredientUse(this.ingredientId);

  final String ingredientId;
  int opening = 0;
  final Map<StockMovementKind, int> moved = {};
  final Map<StockMovementKind, Money> value = {};

  int of(StockMovementKind k) => moved[k] ?? 0;

  /// What orders should have used, by the recipes.
  int get expected =>
      -(of(StockMovementKind.sale) + of(StockMovementKind.returned));

  int get wasted => -of(StockMovementKind.waste);

  /// What counting found missing. Below zero when there was more.
  int get missing => -of(StockMovementKind.count);

  Money get missingValue => -(value[StockMovementKind.count] ?? Money.zero);

  /// What really left the shelf for orders, as far as counts can tell.
  int get actual => expected + missing;

  int get closing => moved.values.fold(opening, (sum, amount) => sum + amount);
}
