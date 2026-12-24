import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'support.dart';

/// Made-up regulars, a voucher, cakes, a shelf and shifts for testing.
Future<void> fillService(TestPos pos) async {
  final db = pos.db;
  final now = pos.now;
  DateTime ago(int days, [int hour = 15]) =>
      DateTime(now.year, now.month, now.day - days, hour);
  HeldMove money(String id, String heldId, int pesos, DateTime at) => HeldMove(
    id: id,
    heldId: heldId,
    at: at,
    amount: Money.pesos(pesos),
    method: PaymentMethod.cash,
  );

  await db.saveCustomer(
    Customer(
      id: 'ana',
      name: 'Ana Test',
      agreedAt: ago(40),
      phone: '0900 000 0001',
      allergies: 'Peanuts',
      canCharge: true,
      creditLimit: const Money.pesos(1000),
    ),
  );
  await db.saveCustomer(
    Customer(id: 'ben', name: 'Ben Sample', agreedAt: ago(20)),
  );
  await db.changeStamps('ana', 9, reason: 'From a paper card', at: ago(3));
  await db.changeStamps('ben', 4, reason: 'From a paper card', at: ago(3));
  await db.openHeld(
    HeldAccount(
      id: 'v1',
      kind: HeldKind.voucher,
      name: 'Cy Sample',
      code: 'ACDEFH',
      createdAt: ago(2),
    ),
    first: money('v1m', 'v1', 500, ago(2)),
  );
  final cake = CakeOrder(
    id: 'cake1',
    createdAt: ago(2),
    name: 'Dee Sample',
    pickupAt: DateTime(now.year, now.month, now.day, 18),
    details: 'Ube, 8 inch, white icing',
    dedication: 'Happy birthday Lola',
    price: const Money.pesos(1500),
  );
  await db.saveCake(cake);
  await db.addCakeDeposit(cake, money('c1m', 'c1h', 500, ago(2)));
  await db.saveCake(
    CakeOrder(
      id: 'cake2',
      createdAt: ago(1),
      name: 'Ana Test',
      customerId: 'ana',
      pickupAt: DateTime(now.year, now.month, now.day + 3, 10),
      details: 'Chocolate, 6 inch',
      price: const Money.pesos(950),
      isReady: true,
    ),
  );
  await db.saveShelfItem(
    ShelfItem(
      id: 'bag',
      kind: ShelfKind.beans,
      name: 'House beans 250 g',
      detail: 'Test origin',
      price: const Money.pesos(420),
      cost: const Money.pesos(260),
      roastedOn: ago(6),
      count: 8,
    ),
  );
  await db.saveShelfItem(
    const ShelfItem(
      id: 'poems',
      kind: ShelfKind.book,
      name: 'A Book of Poems',
      detail: 'Test Author',
      price: Money.pesos(350),
      count: 2,
    ),
  );
  await db.lendBook(
    BookLoan(
      id: 'l1',
      shelfId: 'poems',
      bookName: 'A Book of Poems',
      borrower: 'Ben Sample',
      lentAt: ago(20),
      dueOn: ago(2, 0),
    ),
  );
  for (var d = 1; d <= 3; d++) {
    await db.saveShift(
      Shift(
        id: 's$d',
        staffId: 'owner',
        start: ago(d, 16),
        end: ago(d - 1, 1),
        breaks: [(start: ago(d, 20), end: ago(d, 21))],
      ),
    );
  }
}
