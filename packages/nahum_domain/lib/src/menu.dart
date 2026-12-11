import 'money.dart';

/// Where a ticket for an item is made.
enum Station { bar, kitchen, pastry }

/// A size or style an item can be ordered in, e.g. "Iced 16oz".
final class Variant {
  const Variant({required this.id, required this.name, required this.price});

  final String id;
  final String name;
  final Money price;
}

/// One choice in a modifier group, e.g. "Oat milk +₱50".
final class Modifier {
  const Modifier({
    required this.id,
    required this.name,
    this.price = Money.zero,
  });

  final String id;
  final String name;
  final Money price;
}

/// A set of choices with selection rules, e.g. "Milk substitute: pick 0 or 1".
final class ModifierGroup {
  const ModifierGroup({
    required this.id,
    required this.name,
    required this.modifiers,
    this.minSelected = 0,
    this.maxSelected = 1,
  }) : assert(minSelected >= 0),
       assert(maxSelected >= minSelected);

  final String id;
  final String name;
  final List<Modifier> modifiers;
  final int minSelected;
  final int maxSelected;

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
  });

  final String id;
  final String name;
  final String categoryId;
  final List<Variant> variants;
  final List<String> modifierGroupIds;
  final Station station;
  final bool comingSoon;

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
