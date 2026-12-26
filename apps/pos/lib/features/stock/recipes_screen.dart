import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/forms.dart';
import '../register/menu_provider.dart';
import '../settings/settings_providers.dart';
import 'addon_recipe_screen.dart';
import 'recipe_screen.dart';
import 'stock_providers.dart';

/// What a price leaves once VAT is set aside.
Money withoutVat(Money price, VatStatus vat) =>
    vat == VatStatus.vatRegistered ? splitVat(price).net : price;

/// "Costs ₱48.20, leaves ₱93.76 (66%)", or null while the cost is not
/// known.
String? marginText(RecipeBook book, MenuItem item, Variant v, VatStatus vat) {
  final cost = book.costOfLine(OrderLine(item: item, variant: v));
  if (cost == null) return null;
  final net = withoutVat(v.price, vat);
  final left = net - cost;
  final share = net.isZero
      ? ''
      : ' (${(left.centavos * 100 / net.centavos).round()}%)';
  return 'Costs ${cost.format()}, leaves ${left.format()}$share';
}

/// Every item and add-on with what it costs to make, unfinished ones
/// marked. Tap one to write its recipe.
class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  bool _addOns = false;
  bool _onlyMissing = false;

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    final menu = ref.watch(menuProvider).value;
    final vat =
        ref.watch(cafeSettingsProvider).value?.vatStatus ??
        VatStatus.vatRegistered;
    if (menu == null) {
      return const NahumPage(body: Center(child: CircularProgressIndicator()));
    }
    bool missing(MenuItem i) =>
        i.variants.any((v) => marginText(book, i, v, vat) == null);
    final left = menu.items.where(missing).length;
    return FormPage(
      title: 'Recipes and costs',
      maxWidth: 860,
      children: [
        Wrap(
          spacing: NahumSpace.sm,
          runSpacing: NahumSpace.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('Items'),
              selected: !_addOns,
              showCheckmark: false,
              onSelected: (_) => setState(() => _addOns = false),
            ),
            ChoiceChip(
              label: const Text('Add-ons'),
              selected: _addOns,
              showCheckmark: false,
              onSelected: (_) => setState(() => _addOns = true),
            ),
            if (!_addOns && left > 0)
              FilterChip(
                label: Text('No cost yet  ·  $left'),
                selected: _onlyMissing,
                onSelected: (v) => setState(() => _onlyMissing = v),
              ),
          ],
        ),
        const SizedBox(height: NahumSpace.sm),
        if (book.ingredients.isEmpty)
          const Hint('Add ingredients under Stock first.')
        else if (_addOns)
          ..._addOnRows(menu, book)
        else ...[
          if (vat == VatStatus.vatRegistered)
            const Hint('What is left is after 12% VAT and ingredients.'),
          for (final c in menu.categories)
            if (c.items.where((i) => !_onlyMissing || missing(i)).toList()
                case final items when items.isNotEmpty) ...[
              const SizedBox(height: NahumSpace.lg),
              Text(c.name, style: Theme.of(context).textTheme.titleLarge),
              for (final i in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(i.name),
                  subtitle: Text(
                    i.variants.every((v) => marginText(book, i, v, vat) == null)
                        ? 'No cost yet'
                        : [
                            for (final v in i.variants)
                              [
                                if (i.variants.length > 1) '${v.name}: ',
                                marginText(book, i, v, vat) ?? 'No cost yet',
                              ].join(),
                          ].join('\n'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecipeScreen(item: i),
                    ),
                  ),
                ),
            ],
        ],
      ],
    );
  }

  List<Widget> _addOnRows(MenuCatalog menu, RecipeBook book) => [
    const Hint('An add-on can use more of something, or replace something.'),
    for (final g in menu.modifierGroups.values) ...[
      const SizedBox(height: NahumSpace.lg),
      Text(g.name, style: Theme.of(context).textTheme.titleLarge),
      for (final m in g.modifiers)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(m.name),
          subtitle: Text(
            describeAddOn(book.addOns[m.id] ?? const [], book) ??
                (m.price.isZero ? 'Changes nothing' : 'No cost yet'),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AddOnRecipeScreen(modifier: m),
            ),
          ),
        ),
    ],
  ];
}
