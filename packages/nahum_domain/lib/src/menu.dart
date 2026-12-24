import 'money.dart';

/// Where a ticket for an item is made.
enum Station { bar, kitchen, pastry }

/// A size or style an item can be ordered in, e.g. "Iced 16oz".
final class Variant {
  const Variant({
    required this.id,
    required this.name,
    required this.price,
    this.soldOut = false,
  });

  final String id;
  final String name;
  final Money price;

  /// Something it needs ran out. Worked out from stock, never saved.
  final bool soldOut;

  bool get isHot => name.toLowerCase().startsWith('hot');
}

/// One choice in a modifier group, e.g. "Oat milk +₱50".
final class Modifier {
  const Modifier({
    required this.id,
    required this.name,
    this.price = Money.zero,
    this.soldOut = false,
  });

  final String id;
  final String name;
  final Money price;

  /// Something it needs ran out. Worked out from stock, never saved.
  final bool soldOut;
}

/// A set of choices with selection rules, e.g. "Milk substitute: pick 0 or 1".
final class ModifierGroup {
  const ModifierGroup({
    required this.id,
    required this.name,
    required this.modifiers,
    this.minSelected = 0,
    this.maxSelected = 1,
    this.icedOnly = false,
  }) : assert(minSelected >= 0),
       assert(maxSelected >= minSelected);

  final String id;
  final String name;
  final List<Modifier> modifiers;
  final int minSelected;
  final int maxSelected;

  /// Makes no sense for a hot drink, e.g. how much ice.
  final bool icedOnly;

  bool fits(Variant variant) => !icedOnly || !variant.isHot;

  bool get isRequired => minSelected > 0;
}

/// A sellable menu item.
final class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.variants,
    this.modifierGroupIds = const [],
    this.station = Station.bar,
    this.comingSoon = false,
    this.soldOut = false,
    this.favourite = false,
    this.upsellItemId,
  });

  final String id;
  final String name;
  final String categoryId;
  final List<Variant> variants;
  final List<String> modifierGroupIds;
  final Station station;

  /// On the menu but not sold yet.
  final bool comingSoon;

  /// Ran out today: shown greyed out and cannot be added.
  final bool soldOut;

  /// Kept at the top of the register, under Quick picks.
  final bool favourite;

  /// Another item to suggest when this one is added, e.g. a biscuit with
  /// coffee. Never blocks the sale.
  final String? upsellItemId;

  bool get canSell =>
      !comingSoon && !soldOut && !variants.every((v) => v.soldOut);

  MenuItem copyWith({
    String? name,
    String? categoryId,
    List<Variant>? variants,
    List<String>? modifierGroupIds,
    Station? station,
    bool? comingSoon,
    bool? soldOut,
    bool? favourite,
    String? Function()? upsellItemId,
  }) => MenuItem(
    id: id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    variants: variants ?? this.variants,
    modifierGroupIds: modifierGroupIds ?? this.modifierGroupIds,
    station: station ?? this.station,
    comingSoon: comingSoon ?? this.comingSoon,
    soldOut: soldOut ?? this.soldOut,
    favourite: favourite ?? this.favourite,
    upsellItemId: upsellItemId == null ? this.upsellItemId : upsellItemId(),
  );

  Variant variant(String variantId) => variants.firstWhere(
    (v) => v.id == variantId,
    orElse:
        () =>
            throw ArgumentError.value(
              variantId,
              'variantId',
              'is not a variant of $id',
            ),
  );
}
