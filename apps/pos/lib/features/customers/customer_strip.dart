import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/providers.dart';
import '../register/cart.dart';
import '../register/menu_provider.dart';
import '../register/quick_picks.dart';
import '../settings/settings_providers.dart';
import '../stock/stock_providers.dart';
import 'customer_providers.dart';

/// What to know about the regular on this order: allergies first, then the
/// usual, their stamps and a treat. Only what applies is shown.
class CustomerStrip extends ConsumerWidget {
  const CustomerStrip({super.key, required this.cart});

  final CartState cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = cart.customerId;
    if (id == null) return const SizedBox.shrink();
    final card = ref.watch(customerCardProvider(id)).value;
    if (card == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final settings = ref.watch(cafeSettingsProvider).value;
    final needed = settings?.stampsNeeded ?? 0;
    final usual = _usual(ref, id);
    final canGive =
        cart.discount == null && freeDrink(cart.lines, _stamp) != null;
    final onUs = cart.discount is ManualDiscount
        ? (cart.discount! as ManualDiscount).kind
        : null;
    final treat =
        (settings?.birthdayTreat ?? false) &&
        card.treatIsDue(ref.watch(clockProvider)());

    void give(ManualDiscountKind kind) => ref
        .read(cartProvider.notifier)
        .setDiscount(freeDrink(cart.lines, kind));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (card.customer.allergies case final a?)
          Padding(
            padding: const EdgeInsets.only(bottom: NahumSpace.xs),
            child: Row(
              children: [
                Icon(Icons.warning_amber, size: 20, color: scheme.error),
                const SizedBox(width: NahumSpace.xs),
                Expanded(
                  child: Text(
                    'Allergies: $a',
                    style: text.titleSmall!.copyWith(color: scheme.error),
                  ),
                ),
              ],
            ),
          ),
        if (card.customer.allergies case final a?)
          ..._clashes(ref, a, text, scheme),
        if (card.customer.note case final n?)
          Text(n, style: text.bodySmall, maxLines: 2),
        if (usual != null &&
            cart.channel == null &&
            !cart.lines.any((l) => l.choiceKey == usual.choiceKey))
          TextButton.icon(
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: NahumSpace.xs),
            ),
            onPressed: () => ref.read(cartProvider.notifier).add(usual),
            icon: const Icon(Icons.favorite_outline),
            label: Text('The usual: ${lineWords(usual)}'),
          ),
        if (needed > 0)
          StampCard(
            stamps: card.stamps,
            needed: needed,
            onFree: card.stamps >= needed && canGive
                ? () => give(_stamp)
                : null,
            note: onUs == _stamp ? 'This one is free' : null,
          ),
        if (treat && onUs != ManualDiscountKind.birthday)
          TextButton.icon(
            onPressed: canGive ? () => give(ManualDiscountKind.birthday) : null,
            icon: const Icon(Icons.cake_outlined),
            label: Text(
              canGive
                  ? 'Birthday treat: one free drink'
                  : 'It is birthday time',
            ),
          ),
        const SizedBox(height: NahumSpace.xs),
      ],
    );
  }

  /// What on this order contains something they avoid, and what nobody has
  /// listed allergens for. Says nothing until the menu lists any.
  List<Widget> _clashes(
    WidgetRef ref,
    String allergies,
    TextTheme text,
    ColorScheme scheme,
  ) {
    final menu = ref.watch(menuProvider).value;
    if (menu == null || menu.items.every((i) => i.allergens == null)) {
      return const [];
    }
    final avoid = Allergen.namedIn(allergies);
    final onMenu = {
      for (final l in cart.lines) l.item.name: menu.item(l.item.id)?.allergens,
    };
    final unknown = [
      for (final MapEntry(:key, :value) in onMenu.entries)
        if (value == null) key,
    ];
    return [
      for (final MapEntry(:key, :value) in onMenu.entries)
        if (value?.intersection(avoid) case final bad? when bad.isNotEmpty)
          Text(
            '$key contains ${allergenWords(bad)}',
            style: text.titleSmall!.copyWith(color: scheme.error),
          ),
      if (unknown.isNotEmpty)
        Text(
          'Allergens not listed for ${unknown.join(', ')}. Ask who makes it.',
          style: text.bodySmall,
        )
      else if (avoid.isEmpty && cart.lines.isNotEmpty)
        // Typed in words the list does not know, such as a fruit.
        Text('The menu list cannot check this one.', style: text.bodySmall),
      const SizedBox(height: NahumSpace.xs),
    ];
  }

  static const _stamp = ManualDiscountKind.stampCard;

  OrderLine? _usual(WidgetRef ref, String id) {
    final usual = usualOf(
      ref.watch(customerOrdersProvider(id)).value ?? const [],
    );
    final menu = ref.watch(menuProvider).value;
    if (usual == null || menu == null) return null;
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    return todaysLine(usual, book.asSold(menu), withNote: true);
  }
}

/// "Spanish Latte, Iced 16oz, Less ice".
String lineWords(OrderLine l) => [
  l.item.name,
  if (l.item.variants.length > 1) l.variant.name,
  for (final m in l.modifiers) m.name,
  if (l.note != null) '“${l.note}”',
].join(', ');

/// The paper card, punched: one mark for each paid drink.
class StampCard extends StatelessWidget {
  const StampCard({
    super.key,
    required this.stamps,
    required this.needed,
    this.onFree,
    this.note,
  });

  final int stamps;
  final int needed;

  /// Gives the free drink. Null when it cannot be given now.
  final VoidCallback? onFree;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final full = stamps >= needed;
    final words =
        note ??
        (full
            ? 'Card full: the next drink is free'
            : '$stamps of $needed stamps');
    return Wrap(
      spacing: NahumSpace.sm,
      runSpacing: NahumSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ExcludeSemantics(
          child: Wrap(
            spacing: 3,
            runSpacing: 3,
            children: [
              for (var i = 0; i < needed; i++)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < stamps ? scheme.primary : null,
                    border: Border.all(color: scheme.primary, width: 1.5),
                  ),
                ),
            ],
          ),
        ),
        if (onFree == null)
          Text(words, style: text.bodySmall)
        else
          FilledButton.tonal(
            onPressed: onFree,
            child: const Text('Give the free drink'),
          ),
      ],
    );
  }
}
