import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

/// The order being built at the register.
final class CartState {
  const CartState({this.lines = const []});

  final List<OrderLine> lines;

  bool get isEmpty => lines.isEmpty;
  int get itemCount => lines.fold(0, (n, l) => n + l.quantity);
  Money get total => Money.sum(lines.map((l) => l.total));
  BillTotals get bill => computeBill(grossSales: total);

  CartState copyWith({List<OrderLine>? lines}) =>
      CartState(lines: lines ?? this.lines);
}

final cartProvider = NotifierProvider<Cart, CartState>(Cart.new);

class Cart extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  /// Adds a line, or bumps the quantity of an identical one already there,
  /// so tapping the same latte twice shows "2 ×" instead of two rows.
  void add(OrderLine line) {
    final lines = [...state.lines];
    final i = lines.indexWhere((l) => _sameChoice(l, line));
    if (i >= 0) {
      lines[i] = lines[i].copyWith(quantity: lines[i].quantity + line.quantity);
    } else {
      lines.add(line);
    }
    state = state.copyWith(lines: lines);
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
    return removed;
  }

  void insertAt(int index, OrderLine line) {
    final lines = [...state.lines];
    lines.insert(index.clamp(0, lines.length), line);
    state = state.copyWith(lines: lines);
  }

  void clear() => state = state.copyWith(lines: const []);

  static bool _sameChoice(OrderLine a, OrderLine b) =>
      a.item.id == b.item.id &&
      a.variant.id == b.variant.id &&
      a.note == b.note &&
      a.modifiers.length == b.modifiers.length &&
      a.modifiers.every(b.modifiers.contains);
}
