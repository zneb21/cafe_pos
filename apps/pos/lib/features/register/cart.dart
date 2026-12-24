import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';
import '../settings/settings_providers.dart';
import 'cart_draft.dart';
import '../../data/problem_log.dart';

/// The order being built at the register.
final class CartState {
  const CartState({
    this.lines = const [],
    this.discount,
    this.customerName,
    this.customerId,
    this.type = OrderType.dineIn,
    this.channel,
    this.editing,
    this.tableId,
    this.vatStatus = VatStatus.vatRegistered,
  });

  final List<OrderLine> lines;

  /// A senior/PWD or promo discount for this order, if any.
  final OrderDiscount? discount;

  /// Who to call when it is ready. Optional.
  final String? customerName;

  /// The regular this order is for, if they are in the list.
  final String? customerId;

  final OrderType type;

  /// The delivery app it came through. The lines have its prices.
  final String? channel;

  /// A saved, unpaid order being added to. Null for a new order.
  final Order? editing;

  /// The table this order is for, if any.
  final String? tableId;

  /// The café's VAT status, which decides how discounts are worked out.
  /// An order being added to keeps the status it was made with.
  final VatStatus vatStatus;

  bool get isEmpty => lines.isEmpty;
  int get itemCount => lines.fold(0, (n, l) => n + l.quantity);

  /// Before any discount.
  Money get subtotal => Money.sum(lines.map((l) => l.total));
  BillTotals get bill => billFor(lines, discount, vatStatus: vatStatus);

  /// What the customer pays.
  Money get total => bill.amountDue;

  CartState copyWith({
    List<OrderLine>? lines,
    OrderDiscount? Function()? discount,
    String? Function()? customerName,
    String? Function()? customerId,
    OrderType? type,
    String? Function()? channel,
  }) => CartState(
    lines: lines ?? this.lines,
    discount: discount == null ? this.discount : discount(),
    customerName: customerName == null ? this.customerName : customerName(),
    customerId: customerId == null ? this.customerId : customerId(),
    type: type ?? this.type,
    channel: channel == null ? this.channel : channel(),
    editing: editing,
    tableId: tableId,
    vatStatus: vatStatus,
  );
}

final cartProvider = NotifierProvider<Cart, CartState>(Cart.new);

class Cart extends Notifier<CartState> {
  @override
  CartState build() {
    ref.listen(cafeSettingsProvider, (_, next) {
      final v = next.value?.vatStatus;
      if (v != null && state.editing == null && v != state.vatStatus) {
        state = CartState(
          lines: state.lines,
          discount: state.discount,
          customerName: state.customerName,
          customerId: state.customerId,
          type: state.type,
          channel: state.channel,
          tableId: state.tableId,
          vatStatus: v,
        );
      }
    });
    unawaited(_bringBackDraft());
    return CartState(vatStatus: _vat);
  }

  @override
  set state(CartState next) {
    super.state = _refitFreeDrink(next);
    unawaited(_keepDraft(super.state));
  }

  /// A free drink is the dearest one on the order, whatever is added or
  /// taken off later. With no drink left there is nothing to give.
  static CartState _refitFreeDrink(CartState cart) {
    final d = cart.discount;
    if (d is! ManualDiscount || !d.kind.isFreeDrink) return cart;
    final now = freeDrink(cart.lines, d.kind);
    if (now?.amount == d.amount && now?.reason == d.reason) return cart;
    return cart.copyWith(discount: () => now);
  }

  /// Every change is saved, so an order survives the app or the device
  /// stopping half-way.
  Future<void> _keepDraft(CartState cart) async {
    try {
      await ref
          .read(databaseProvider)
          .setState(PosDatabase.draftKey, encodeDraft(cart));
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
  }

  Future<void> _bringBackDraft() async {
    try {
      final db = ref.read(databaseProvider);
      final saved = await db.state(PosDatabase.draftKey);
      if (saved == null) return;
      final draft = await decodeDraft(saved, db);
      if (draft == null || !ref.mounted) return;
      // Someone already started a new order: theirs wins.
      if (state.isEmpty && state.editing == null && state.tableId == null) {
        super.state = draft;
      }
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
  }

  VatStatus get _vat =>
      ref.read(cafeSettingsProvider).value?.vatStatus ??
      VatStatus.vatRegistered;

  /// Adds a line, or bumps the quantity of an identical one already there,
  /// so tapping the same latte twice shows "2 ×" instead of two rows.
  void add(OrderLine line) {
    final lines = [...state.lines];
    final i = lines.indexWhere((l) => l.sameChoiceAs(line));
    if (i >= 0) {
      lines[i] = lines[i].copyWith(quantity: lines[i].quantity + line.quantity);
    } else {
      lines.add(line);
    }
    state = state.copyWith(lines: lines);
  }

  /// Changes a line in place. If it becomes the same as another line, the
  /// two become one.
  void replaceAt(int index, OrderLine line) {
    final lines = [...state.lines]..[index] = line;
    final twin = lines.indexWhere((l) => l != line && l.sameChoiceAs(line));
    if (twin >= 0) {
      lines[twin] = lines[twin].copyWith(
        quantity: lines[twin].quantity + line.quantity,
      );
      lines.removeAt(index);
    }
    state = state.copyWith(lines: lines);
    if (twin >= 0) _dropItemDiscount();
  }

  void setQuantity(int index, int quantity) {
    if (quantity < 1) {
      removeAt(index);
      return;
    }
    final lines = [...state.lines];
    lines[index] = lines[index].copyWith(quantity: quantity);
    state = state.copyWith(lines: lines);
  }

  /// Removes a line and returns it so the caller can offer Undo.
  OrderLine removeAt(int index) {
    final lines = [...state.lines];
    final removed = lines.removeAt(index);
    state = state.copyWith(lines: lines);
    _dropItemDiscount();
    return removed;
  }

  void insertAt(int index, OrderLine line) {
    final lines = [...state.lines];
    lines.insert(index.clamp(0, lines.length), line);
    state = state.copyWith(lines: lines);
    _dropItemDiscount();
  }

  /// Counts the slips used, so the screen can tell a new one from an
  /// emptied one.
  int get slip => _slip;
  int _slip = 0;

  void clear() {
    _slip++;
    state = CartState(vatStatus: _vat);
  }

  /// Puts back a cart that was cleared, for Undo.
  void restore(CartState saved) => state = saved;

  void setDiscount(OrderDiscount? discount) =>
      state = state.copyWith(discount: () => discount);

  void setName(String? name) {
    final trimmed = name?.trim();
    state = state.copyWith(
      customerName: () => trimmed == null || trimmed.isEmpty ? null : trimmed,
      customerId: () => null,
      discount: _withoutCard,
    );
  }

  /// Puts a regular on the order.
  void setCustomer(Customer customer) {
    final same = customer.id == state.customerId;
    state = state.copyWith(
      customerName: () => customer.name,
      customerId: () => customer.id,
      discount: same ? null : _withoutCard,
    );
  }

  /// A free drink belongs to one person's card, not to the order.
  OrderDiscount? _withoutCard() => switch (state.discount) {
    ManualDiscount(:final kind) when kind.isFreeDrink => null,
    final other => other,
  };

  /// Changes the order type. For a delivery app, [app], or back from one,
  /// the lines take the prices on [menu], which is at counter prices.
  void setType(OrderType type, {DeliveryApp? app, MenuCatalog? menu}) {
    var lines = state.lines;
    if (app?.name != state.channel && menu != null) {
      final prices = app == null ? menu : app.onMenu(menu);
      lines = [for (final l in lines) repriced(l, prices)];
    }
    state = state.copyWith(type: type, channel: () => app?.name, lines: lines);
  }

  /// Loads a saved, unpaid order so items can be added to it.
  void resume(Order order) => state = CartState(
    lines: order.lines,
    discount: order.discount,
    customerName: order.customerName,
    customerId: order.customerId,
    type: order.type,
    channel: order.channel,
    editing: order,
    tableId: order.tableId,
    vatStatus: order.vatStatus,
  );

  /// Starts a new dine-in order for a table.
  void startForTable(String tableId) => state = CartState(
    type: OrderType.dineIn,
    tableId: tableId,
    vatStatus: _vat,
  );

  /// Line positions shift when a line is removed or put back, so a
  /// discount tied to particular items no longer fits and is dropped.
  void _dropItemDiscount() {
    final d = state.discount;
    if (d is StatutoryDiscount && d.lineIndexes != null) {
      state = state.copyWith(discount: () => null);
    }
  }
}
