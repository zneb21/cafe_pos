import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

void main() {
  late PosDatabase db;
  setUp(() => db = PosDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  var n = 0;
  Future<void> sell(String item, DateTime at, {String? voided}) {
    const v = Variant(id: 'v', name: 'One', price: Money.pesos(100));
    var o = Order(
      id: 'o${++n}',
      number: n,
      createdAt: at,
      lines: [
        OrderLine(
          item: MenuItem(
            id: item,
            name: item,
            categoryId: 'c',
            variants: const [v],
          ),
          variant: v,
        ),
      ],
    );
    if (voided != null) o = o.voided(voided);
    return db.saveOrder(o);
  }

  final now = DateTime(2026, 12, 11, 23, 30);
  final since = now.subtract(const Duration(days: 28));
  Future<List<String>> popular() => db.popularAround(now, since: since);

  test('nothing is suggested until there is enough history', () async {
    for (var i = 0; i < 19; i++) {
      await sell('latte', now.subtract(Duration(days: i % 9)));
    }
    expect(await popular(), isEmpty);
  });

  test(
    'counts this time of day only, across midnight, without voids',
    () async {
      for (var i = 0; i < 20; i++) {
        await sell('latte', now.subtract(Duration(days: i % 9)));
      }
      for (var i = 0; i < 25; i++) {
        // 1 AM, still within two hours of 11:30 PM.
        await sell('ramen', DateTime(2026, 12, 2 + i % 9, 1));
        await sell('silog', DateTime(2026, 12, 2 + i % 9, 8));
        await sell('tea', now.subtract(const Duration(days: 1)), voided: 'x');
        await sell('old', now.subtract(const Duration(days: 40)));
      }
      expect(await popular(), ['ramen', 'latte']);
    },
  );

  test('the last order leaves out voided ones', () async {
    expect(await db.lastOrder(), isNull);
    await sell('latte', now);
    await sell('tea', now, voided: 'mistake');
    expect((await db.lastOrder())!.lines.single.item.id, 'latte');
  });
}
