import 'allergen.dart';
import 'insight.dart' show weekdayNames;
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

/// When an item is served, e.g. breakfast until 11 AM. Times are minutes
/// after midnight; an end before the start goes past midnight.
final class ServedHours {
  const ServedHours({
    required this.from,
    required this.to,
    this.days = const {},
  });

  final int from;
  final int to;

  /// Weekdays it is served, 1 for Monday. Empty means every day.
  final Set<int> days;

  /// Whether it is served at [now] on the business day [day]: 1 AM on
  /// Saturday is still Friday night.
  bool isOpen(DateTime now, DateTime day) {
    if (days.isNotEmpty && !days.contains(day.weekday)) return false;
    final t = now.hour * 60 + now.minute;
    if (from == to) return true;
    return from < to ? t >= from && t < to : t >= from || t < to;
  }

  static String _time(int minutes) {
    final h = minutes ~/ 60 % 24;
    final m = minutes % 60;
    return '${h % 12 == 0 ? 12 : h % 12}'
        '${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'} '
        '${h < 12 ? 'AM' : 'PM'}';
  }

  /// "6 AM to 11 AM, Sat and Sun"
  String get label {
    final names = [
      for (final d in days.toList()..sort())
        weekdayNames[d - 1].substring(0, 3),
    ];
    return [
      if (from != to) '${_time(from)} to ${_time(to)}',
      if (names.length == 1)
        names.single
      else if (names.isNotEmpty)
        '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}',
    ].join(', ');
  }

  @override
  bool operator ==(Object other) =>
      other is ServedHours && other.label == label;

  @override
  int get hashCode => label.hashCode;
}

/// New prices decided ahead of time, by variant id. They take over when the
/// business day [from] is opened.
final class PlannedPrices {
  const PlannedPrices({required this.from, required this.prices});

  final DateTime from;
  final Map<String, Money> prices;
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
    this.photo,
    this.allergens,
    this.served,
    this.planned,
    this.notNow,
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

  /// The picture's file name.
  final String? photo;

  /// What it contains. Empty means none of them; null means nobody has
  /// said, which is not the same.
  final Set<Allergen>? allergens;

  /// When it is served; null for always.
  final ServedHours? served;

  /// Prices that change on a later day.
  final PlannedPrices? planned;

  /// Why it is not served at this hour. Worked out, never saved.
  final String? notNow;

  bool get canSell =>
      notNow == null &&
      !comingSoon &&
      !soldOut &&
      !variants.every((v) => v.soldOut);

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
    String? Function()? photo,
    Set<Allergen>? Function()? allergens,
    ServedHours? Function()? served,
    PlannedPrices? Function()? planned,
    String? Function()? notNow,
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
    photo: photo == null ? this.photo : photo(),
    allergens: allergens == null ? this.allergens : allergens(),
    served: served == null ? this.served : served(),
    planned: planned == null ? this.planned : planned(),
    notNow: notNow == null ? this.notNow : notNow(),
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
