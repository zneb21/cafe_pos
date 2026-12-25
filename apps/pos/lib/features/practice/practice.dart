import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/photo_store.dart';
import '../../data/problem_log.dart';
import '../register/menu_provider.dart';

/// The PIN of everyone in practice; the real ones stay where they are.
const practicePin = '1234';

/// Orders already there when practice starts.
const practiceOrders = 4;

/// Whether this is practice, and how to go in or out of it.
class PracticeMode {
  const PracticeMode.off(this.start) : isOn = false, leave = null;
  const PracticeMode.on(this.leave) : isOn = true, start = null;

  final bool isOn;
  final Future<void> Function(StaffMember who)? start;
  final Future<void> Function()? leave;
}

final practiceProvider = Provider<PracticeMode>(
  (ref) => const PracticeMode.off(null),
);

/// Fills an empty practice café: the real menu, tables and settings, with
/// made-up orders and one made-up regular. No real customer, sale, PIN or
/// payment QR code is copied.
Future<void> fillPractice({
  required PosDatabase from,
  required PhotoStore fromPhotos,
  required PosDatabase to,
  required PhotoStore toPhotos,
  required StaffMember who,
  required DateTime now,
}) async {
  final settings = await from.cafeSettings();
  await to.saveCafeSettings(
    settings.copyWith(name: '${settings.name} (practice)', setupDone: true),
  );
  var menu = MenuCatalog.fromJson(
    jsonDecode(await from.menuJson() ?? await bundledMenuJson())
        as Map<String, Object?>,
  );
  for (final item in menu.items.toList()) {
    final photo = item.photo;
    if (photo == null) continue;
    String? copy;
    try {
      copy = await toPhotos.save('menu', await fromPhotos.read(photo));
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
    menu = menu.withItem(item.copyWith(photo: () => copy));
  }
  await to.saveMenuJson(jsonEncode(menu.toJson()), now);
  for (final t in await from.cafeTablesList()) {
    await to.saveTable(t);
  }
  await to.addStaff(who, PinHash.create(practicePin));
  final today = to.businessDay.dateOf(now);
  await to.openDay(today, const Money.pesos(1000));

  final regular = Customer(
    id: 'practice',
    name: 'Practice Regular',
    agreedAt: now,
    allergies: 'Peanuts',
    canCharge: true,
    creditLimit: const Money.pesos(1000),
  );
  await to.saveCustomer(regular);
  final items = [
    for (final i in menu.items)
      if (i.canSell) i,
  ];
  if (items.isEmpty) return;
  for (var n = 0; n < practiceOrders; n++) {
    final item = items[n * 3 % items.length];
    // Never before the café opened today.
    final start = to.businessDay.startOf(today);
    final past = now.subtract(Duration(minutes: 50 - n * 12));
    var o = Order(
      id: 'practice$n',
      number: n + 1,
      createdAt: past.isBefore(start) ? start : past,
      lines: [
        OrderLine(
          item: item,
          variant: item.variants.first,
          quantity: 1 + n % 2,
        ),
      ],
      customerName: n == 1 ? regular.name : 'Practice ${n + 1}',
      customerId: n == 1 ? regular.id : null,
      staffId: who.id,
      payLater: n == 3 ? PayLater.tab : null,
    );
    if (n != 3) {
      o = o.pay(
        paymentId: 'practicePay$n',
        method: n.isEven ? PaymentMethod.cash : PaymentMethod.gcash,
        tendered: o.total,
        at: o.createdAt,
      );
    }
    await to.saveOrder(o);
    if (n < 2) await to.setPrepStage(o.id, PrepStage.done, o.createdAt);
  }
}

/// Always at the top while practising, over every screen and message.
class PracticeBanner extends ConsumerWidget {
  const PracticeBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final practice = ref.watch(practiceProvider);
    if (!practice.isOn) return child;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        // It is on every screen, so large text must not let it fill one.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Material(
            color: scheme.tertiary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(left: NahumSpace.md),
                child: Row(
                  children: [
                    Icon(Icons.school_outlined, color: scheme.onTertiary),
                    const SizedBox(width: NahumSpace.sm),
                    Expanded(
                      child: Text(
                        'Practice. Nothing here is saved.',
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: scheme.onTertiary,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.onTertiary,
                      ),
                      onPressed: practice.leave,
                      child: const Text('Stop practising'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
