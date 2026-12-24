import 'menu.dart';
import 'money.dart';

/// One line on an order: an item in a chosen variant with its modifiers.
final class OrderLine {
  OrderLine({
    required this.item,
    required this.variant,
    this.modifiers = const [],
    this.quantity = 1,
    this.note,
    this.cost,
  }) {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'must be at least 1');
    }
    if (!item.variants.contains(variant)) {
      throw ArgumentError.value(
        variant.id,
        'variant',
        'is not a variant of ${item.id}',
      );
    }
  }

  final MenuItem item;
  final Variant variant;
  final List<Modifier> modifiers;
  final int quantity;
  final String? note;

  /// What the whole line cost to make when it was sold, if that was known.
  /// Set on saved orders only.
  final Money? cost;

  /// Price of one unit: the variant plus every modifier.
  Money get unitPrice =>
      variant.price + Money.sum(modifiers.map((m) => m.price));

  Money get total => unitPrice * quantity;

  OrderLine copyWith({
    int? quantity,
    List<Modifier>? modifiers,
    String? note,
  }) => OrderLine(
    item: item,
    variant: variant,
    modifiers: modifiers ?? this.modifiers,
    quantity: quantity ?? this.quantity,
    note: note ?? this.note,
  );

  /// Made exactly the same way: same item, size, extras and note. Compares
  /// ids, so a line saved earlier matches one picked from today's menu.
  bool sameChoiceAs(OrderLine other) => choiceKey == other.choiceKey;

  String get choiceKey => [
    item.id,
    variant.id,
    ...(modifiers.map((m) => m.id).toList()..sort()),
    'note:${note ?? ''}',
  ].join('|');
}

/// Checks a set of chosen modifiers against a group's min/max rules.
/// Returns a message for the cashier, or null when the selection is valid.
String? validateSelection(ModifierGroup group, List<Modifier> chosen) {
  final inGroup = chosen.where(group.modifiers.contains).length;
  if (inGroup < group.minSelected) {
    return group.minSelected == 1
        ? 'Choose a ${group.name.toLowerCase()}.'
        : 'Choose at least ${group.minSelected} for ${group.name}.';
  }
  if (inGroup > group.maxSelected) {
    return group.maxSelected == 1
        ? 'Choose only one ${group.name.toLowerCase()}.'
        : 'Choose up to ${group.maxSelected} for ${group.name}.';
  }
  return null;
}
