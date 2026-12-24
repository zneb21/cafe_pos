import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'support.dart';

/// A shelf with recipes for one drink. Every number here is made up for
/// testing.
Future<void> fillStock(TestPos pos) async {
  final db = pos.db;
  final at = pos.now.subtract(const Duration(days: 1));
  await db.saveSupplier(
    const Supplier(id: 's1', name: 'Test Dairy', contact: 'Text the shop'),
  );
  for (final i in const [
    Ingredient(
      id: 'beans',
      name: 'Coffee beans',
      unit: StockUnit.gram,
      packName: '1 kg bag',
      packSize: 1000000,
      onHand: 2000000,
      cost: Money.pesos(800),
    ),
    Ingredient(
      id: 'milk',
      name: 'Fresh milk',
      unit: StockUnit.milliliter,
      packName: '1 L carton',
      packSize: 1000000,
      supplierId: 's1',
      onHand: 1500000,
      lowAt: 2000000,
      target: 6000000,
      cost: Money.pesos(100),
    ),
    Ingredient(
      id: 'oat',
      name: 'Oat drink',
      unit: StockUnit.milliliter,
      onHand: 1000000,
      cost: Money.pesos(200),
      autoSoldOut: true,
    ),
    Ingredient(
      id: 'cup',
      name: 'Cold cup 16oz',
      unit: StockUnit.piece,
      onHand: 100000,
      cost: Money.pesos(5000),
    ),
    Ingredient(
      id: 'brew',
      name: 'Cold brew',
      unit: StockUnit.milliliter,
      batch: BatchRecipe(makes: 1000000, parts: [RecipePart('beans', 100000)]),
    ),
  ]) {
    await db.saveIngredient(i, at: at);
  }
  await db.saveRecipe('nahum-latte', 'i16', const [
    RecipePart('beans', 18000),
    RecipePart('milk', 200000),
    RecipePart('cup', 1000),
  ]);
  await db.saveAddOn('oat-milk', const [SwapsPart(from: 'milk', to: 'oat')]);
}
