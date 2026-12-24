import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../customers/customer_providers.dart';
import '../order_refresh.dart';
import '../register/payment.dart';

/// Beans, books and other things sold by the piece.
final shelfProvider = FutureProvider<List<ShelfItem>>(
  (ref) => ref.watch(databaseProvider).shelf(),
);

final booksOutProvider = FutureProvider<List<BookLoan>>(
  (ref) => ref.watch(databaseProvider).booksOut(),
);

final shelfActionsProvider = Provider<ShelfActions>(ShelfActions.new);

class ShelfActions {
  ShelfActions(this._ref);

  final Ref _ref;

  PosDatabase get _db => _ref.read(databaseProvider);
  DateTime get _now => _ref.read(clockProvider)();

  Future<void> save(ShelfItem item, {ShelfItem? before}) async {
    await _db.saveShelfItem(item);
    final changes = [
      if (before == null)
        'added at ${item.price.format()}'
      else ...[
        if (before.price != item.price)
          '${before.price.format()} to ${item.price.format()}',
        if (before.count != item.count)
          item.count > before.count
              ? '${item.count - before.count} more'
              : '${before.count - item.count} fewer',
        if (item.hidden && !before.hidden) 'taken off the shelf',
      ],
    ];
    if (changes.isNotEmpty) {
      await _ref
          .read(auditProvider)
          .record(
            AuditAction.shelfChanged,
            '${item.name}: ${changes.join(', ')}',
          );
    }
    refreshAfterOrderChange(_ref);
  }

  Future<void> lend(
    ShelfItem book,
    String borrower, {
    String? customerId,
    DateTime? dueOn,
    Money? deposit,
    PaymentResult? paid,
  }) async {
    await _db.lendBook(
      BookLoan(
        id: newId(),
        shelfId: book.id,
        bookName: book.name,
        borrower: borrower,
        customerId: customerId,
        lentAt: _now,
        dueOn: dueOn,
      ),
      deposit: deposit == null || paid == null
          ? null
          : _ref.read(customerActionsProvider).received(newId(), deposit, paid),
    );
    if (deposit != null && paid != null) {
      await _ref
          .read(auditProvider)
          .record(
            AuditAction.moneyHeld,
            'Deposit for a lent book, by ${paid.method.name}',
            amount: deposit,
          );
    }
    refreshAfterOrderChange(_ref);
  }

  Future<HeldAccount?> deposit(BookLoan loan) async =>
      loan.heldId == null ? null : _db.heldAccount(loan.heldId!);

  Future<void> takeBack(BookLoan loan) async {
    await _db.returnBook(loan.id, _now);
    refreshAfterOrderChange(_ref);
  }
}
