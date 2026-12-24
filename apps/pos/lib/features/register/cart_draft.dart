import 'dart:convert';

import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'cart.dart';

/// The order being built as text, or null when there is nothing to keep.
String? encodeDraft(CartState cart) {
  if (cart.isEmpty && cart.editing == null) return null;
  return jsonEncode({
    'type': cart.type.name,
    'channel': cart.channel,
    'vatStatus': cart.vatStatus.name,
    'customerName': cart.customerName,
    'customerId': cart.customerId,
    'tableId': cart.tableId,
    'editing': cart.editing?.id,
    'discount': _discountJson(cart.discount),
    'lines': [
      for (final l in cart.lines)
        {
          'item': {
            'id': l.item.id,
            'name': l.item.name,
            'categoryId': l.item.categoryId,
            'station': l.item.station.name,
            'groups': l.item.modifierGroupIds,
            'variants': [
              for (final v in l.item.variants)
                {'id': v.id, 'name': v.name, 'price': v.price.centavos},
            ],
          },
          'variant': l.variant.id,
          'modifiers': [
            for (final m in l.modifiers)
              {'id': m.id, 'name': m.name, 'price': m.price.centavos},
          ],
          'quantity': l.quantity,
          'note': l.note,
        },
    ],
  });
}

/// Reads [encodeDraft]'s text back. Null when it was adding to a saved
/// order that can no longer change (paid or voided meanwhile).
Future<CartState?> decodeDraft(String text, PosDatabase db) async {
  final j = jsonDecode(text) as Map<String, Object?>;
  Order? editing;
  if (j['editing'] case final String id) {
    editing = await db.order(id);
    if (editing == null || editing.isVoided || editing.balance <= Money.zero) {
      return null;
    }
  }
  return CartState(
    type: OrderType.values.byName(j['type']! as String),
    channel: j['channel'] as String?,
    vatStatus: VatStatus.values.byName(j['vatStatus']! as String),
    customerName: j['customerName'] as String?,
    customerId: j['customerId'] as String?,
    tableId: j['tableId'] as String?,
    editing: editing,
    discount: _discountFrom(j['discount'] as Map<String, Object?>?),
    lines: [
      for (final l in (j['lines']! as List).cast<Map<String, Object?>>())
        _line(l),
    ],
  );
}

OrderLine _line(Map<String, Object?> l) {
  final i = l['item']! as Map<String, Object?>;
  final item = MenuItem(
    id: i['id']! as String,
    name: i['name']! as String,
    categoryId: i['categoryId']! as String,
    station: Station.values.byName(i['station']! as String),
    modifierGroupIds: (i['groups']! as List).cast<String>(),
    variants: [
      for (final v in (i['variants']! as List).cast<Map<String, Object?>>())
        Variant(
          id: v['id']! as String,
          name: v['name']! as String,
          price: Money(v['price']! as int),
        ),
    ],
  );
  return OrderLine(
    item: item,
    variant: item.variant(l['variant']! as String),
    modifiers: [
      for (final m in (l['modifiers']! as List).cast<Map<String, Object?>>())
        Modifier(
          id: m['id']! as String,
          name: m['name']! as String,
          price: Money(m['price']! as int),
        ),
    ],
    quantity: l['quantity']! as int,
    note: l['note'] as String?,
  );
}

Map<String, Object?>? _discountJson(OrderDiscount? discount) =>
    switch (discount) {
      null => null,
      final StatutoryDiscount d => {
        'holders': [
          for (final h in d.holders)
            {'type': h.type.name, 'id': h.idNumber, 'name': h.name},
        ],
        'diners': d.diners,
        'lines': d.lineIndexes,
        'rule': d.ruleVersion,
      },
      final ManualDiscount d => {
        'kind': d.kind.name,
        'reason': d.reason,
        'percent': d.percentBasisPoints,
        'amount': d.amount?.centavos,
      },
    };

OrderDiscount? _discountFrom(Map<String, Object?>? j) {
  if (j == null) return null;
  if (j['holders'] case final List<Object?> holders) {
    return StatutoryDiscount(
      holders: [
        for (final h in holders.cast<Map<String, Object?>>())
          DiscountHolder(
            type: SpecialDiscountType.values.byName(h['type']! as String),
            idNumber: h['id']! as String,
            name: h['name']! as String,
          ),
      ],
      diners: j['diners'] as int?,
      lineIndexes: (j['lines'] as List?)?.cast<int>(),
      ruleVersion: j['rule']! as int,
    );
  }
  final amount = j['amount'] as int?;
  return ManualDiscount(
    kind: ManualDiscountKind.values.byName(j['kind']! as String),
    reason: j['reason']! as String,
    percentBasisPoints: j['percent'] as int?,
    amount: amount == null ? null : Money(amount),
  );
}
