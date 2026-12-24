import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/forms.dart';
import 'stock_providers.dart';

/// "2 × 1 L carton", or the plain amount when it has no pack.
String buyText(Ingredient i) {
  final pack = i.packSize;
  if (pack == null || pack <= 0) return i.unit.format(i.toBuy);
  final n = i.toBuy ~/ pack;
  return '$n × ${i.packName.isEmpty ? i.unit.format(pack) : i.packName}';
}

/// What to buy, by supplier, ready to copy into a message.
class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    final suppliers = {
      for (final s in ref.watch(suppliersProvider).value ?? const <Supplier>[])
        s.id: s,
    };
    final bySupplier = <Supplier?, List<Ingredient>>{};
    for (final i in book.ingredients.values) {
      // What is made here is prepared, not bought.
      if (i.toBuy > 0 && i.batch == null) {
        bySupplier.putIfAbsent(suppliers[i.supplierId], () => []).add(i);
      }
    }
    final groups = bySupplier.entries.toList()
      ..sort((a, b) => (a.key?.name ?? '~').compareTo(b.key?.name ?? '~'));
    final toMake = [
      for (final i in book.ingredients.values)
        if (i.isLow && i.batch != null) i,
    ];
    final words = [
      for (final g in groups) ...[
        g.key?.name ?? 'Anywhere',
        for (final i in g.value) '- ${i.name}: ${buyText(i)}',
        '',
      ],
    ].join('\n').trim();
    final text = Theme.of(context).textTheme;
    return FormPage(
      title: 'Shopping list',
      bottom: words.isEmpty
          ? null
          : FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: words));
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('List copied.')));
                }
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy the list'),
            ),
      children: [
        if (groups.isEmpty && toMake.isEmpty)
          const EmptyNote(
            compact: true,
            title: 'Nothing to buy',
            body: 'Items show up here when they reach their low mark.',
          ),
        for (final g in groups) ...[
          Text(g.key?.name ?? 'Anywhere', style: text.titleLarge),
          if (g.key?.contact.isNotEmpty ?? false) Hint(g.key!.contact),
          for (final i in g.value)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(i.name),
              subtitle: Text('${i.unit.format(i.onHand)} left'),
              trailing: Text(buyText(i), style: text.titleMedium!.tabular),
            ),
          const SizedBox(height: NahumSpace.md),
        ],
        if (toMake.isNotEmpty) ...[
          Text('To make here', style: text.titleLarge),
          for (final i in toMake)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(i.name),
              subtitle: Text('${i.unit.format(i.onHand)} left'),
            ),
        ],
      ],
    );
  }
}
