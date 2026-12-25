import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/day_choice.dart';
import '../../common/format.dart';
import '../history/order_detail_screen.dart';
import '../staff/staff_providers.dart';
import 'audit.dart';
import '../../common/problem.dart';

/// Voids, refunds, discounts and other sensitive actions, day by day.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(activityLogProvider);
    final staff = ref.watch(allStaffProvider).value ?? const [];
    String nameOf(String? id) =>
        staff.where((s) => s.id == id).firstOrNull?.name ?? 'Someone';

    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(NahumSpace.sm),
                child: DayPickerBar(provider: activityDayProvider),
              ),
              Expanded(
                child: log.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, s) => LoadProblem(
                    'Could not load the activity.',
                    error: e,
                    stack: s,
                    onRetry: () => ref.invalidate(activityLogProvider),
                  ),
                  data: (entries) => entries.isEmpty
                      ? const EmptyNote(
                          title: 'A quiet day',
                          body:
                              'Voids, refunds, discounts and wrong passwords '
                              'appear here.',
                        )
                      : ListView.separated(
                          itemCount: entries.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final e = entries[i];
                            final who = e.staffId == null
                                ? ''
                                : nameOf(e.staffId);
                            return ListTile(
                              leading: Icon(_icon(e.action)),
                              title: Text(e.action.label),
                              subtitle: Text(
                                [
                                  e.detail,
                                  [
                                    formatTime(e.at),
                                    if (who.isNotEmpty) who,
                                  ].join('  ·  '),
                                ].join('\n'),
                              ),
                              isThreeLine: true,
                              trailing: e.amount == null
                                  ? null
                                  : Text(
                                      e.amount!.format(),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium!.tabular,
                                    ),
                              onTap: e.orderId == null
                                  ? null
                                  : () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => OrderDetailScreen(
                                          orderId: e.orderId!,
                                        ),
                                      ),
                                    ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _icon(AuditAction a) => switch (a) {
    AuditAction.orderVoided => Icons.block,
    AuditAction.refundGiven => Icons.undo,
    AuditAction.discountGiven => Icons.sell_outlined,
    AuditAction.dayReopened => Icons.lock_open,
    AuditAction.dayClosed => Icons.nights_stay_outlined,
    AuditAction.staffAdded => Icons.person_add_alt,
    AuditAction.staffChanged => Icons.manage_accounts_outlined,
    AuditAction.wrongPin => Icons.pin_outlined,
    AuditAction.expenseRemoved => Icons.receipt_outlined,
    AuditAction.menuChanged => Icons.restaurant_menu,
    AuditAction.settingsChanged => Icons.settings_outlined,
    AuditAction.stockReceived => Icons.local_shipping_outlined,
    AuditAction.stockWasted => Icons.delete_outline,
    AuditAction.stockCounted => Icons.fact_check_outlined,
    AuditAction.stockChanged => Icons.inventory_2_outlined,
    AuditAction.accountChanged => Icons.menu_book_outlined,
    AuditAction.debtWrittenOff => Icons.money_off,
    AuditAction.moneyHeld => Icons.savings_outlined,
    AuditAction.heldReturned => Icons.undo,
    AuditAction.stampsChanged => Icons.local_cafe_outlined,
    AuditAction.customerRemoved => Icons.person_remove_outlined,
    AuditAction.cakeOrdered => Icons.cake_outlined,
    AuditAction.cakeCancelled => Icons.cancel_outlined,
    AuditAction.shelfChanged => Icons.menu_book_outlined,
    AuditAction.hoursChanged => Icons.schedule,
    AuditAction.practised => Icons.school_outlined,
    AuditAction.dataRestored => Icons.settings_backup_restore,
  };
}
