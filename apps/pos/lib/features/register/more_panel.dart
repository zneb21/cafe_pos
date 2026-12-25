import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/providers.dart';
import '../audit/activity_screen.dart';
import '../backup/backup_screen.dart';
import '../cakes/cake_providers.dart';
import '../cakes/cakes_screen.dart';
import '../customers/customers_screen.dart';
import '../day/closing_screen.dart';
import '../expenses/expenses_screen.dart';
import '../help/help_screen.dart';
import '../history/history_screen.dart';
import '../menu_admin/menu_admin_screen.dart';
import '../money/money_screen.dart';
import '../payments/payment_photos_screen.dart';
import '../practice/practice.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../shelf/shelf_screen.dart';
import '../staff/hours_screen.dart';
import '../staff/staff_providers.dart';
import '../staff/staff_screen.dart';
import '../stock/stock_providers.dart';
import '../story/story_screen.dart';
import '../stock/stock_screen.dart';
import '../tables/tables_screen.dart';
import '../unpaid/unpaid_screen.dart';

/// Opens every other part of the app, in three groups. Each person sees
/// only what their role can use. After closing, the parts that take or give
/// money are left out, so the count stays true.
Future<void> showMorePanel(
  BuildContext context, {
  bool dayClosed = false,
}) async {
  final go = await showDialog<Widget>(
    context: context,
    builder: (_) => _MorePanel(dayClosed: dayClosed),
  );
  if (go != null && context.mounted) {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => go));
  }
}

class _MorePanel extends ConsumerWidget {
  const _MorePanel({required this.dayClosed});

  final bool dayClosed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentStaffProvider);
    final role = me?.role;
    final text = Theme.of(context).textTheme;
    final now = ref.watch(clockProvider)();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final cakes = (ref.watch(openCakesProvider).value ?? const [])
        .where((c) => c.pickupAt.isBefore(tomorrow))
        .length;
    final low = ref.watch(
      recipeBookProvider.select(
        (b) => b.value?.ingredients.values.where((i) => i.isLow).length ?? 0,
      ),
    );
    final money = role?.canSeeMoney ?? false;
    final reports = role?.canSeeReports ?? false;

    final groups = <String, List<_Place>>{
      if (!dayClosed)
        'At the counter': [
          const _Place(
            'Tables',
            Icons.table_restaurant_outlined,
            TablesScreen(),
          ),
          const _Place('Orders', Icons.history, HistoryScreen()),
          const _Place(
            'Unpaid orders',
            Icons.receipt_long_outlined,
            UnpaidScreen(),
          ),
          const _Place('Customers', Icons.people_outline, CustomersScreen()),
          _Place(
            'Cakes',
            Icons.cake_outlined,
            const CakesScreen(),
            note: cakes == 0 ? null : '$cakes today',
          ),
          const _Place(
            'Beans & books',
            Icons.menu_book_outlined,
            ShelfScreen(),
          ),
        ],
      'Money & records': [
        if (money)
          const _Place('Money', Icons.payments_outlined, MoneyScreen()),
        if (reports) ...[
          const _Place('Reports', Icons.insights_outlined, ReportsScreen()),
          const _Place('Story', Icons.auto_stories_outlined, StoryScreen()),
          if (!dayClosed)
            const _Place('Expenses', Icons.receipt_outlined, ExpensesScreen()),
        ],
        const _Place(
          'Payment photos',
          Icons.photo_library_outlined,
          PaymentPhotosScreen(),
        ),
        if (money)
          const _Place('Activity', Icons.manage_search, ActivityScreen()),
      ],
      'The café': [
        if (role?.canUseStock ?? false)
          _Place(
            'Stock',
            Icons.inventory_2_outlined,
            const StockScreen(),
            note: low == 0 ? null : '$low low',
          ),
        if (role?.canEditMenu ?? false)
          const _Place('Menu', Icons.restaurant_menu, MenuAdminScreen()),
        const _Place('Time clock', Icons.schedule, HoursScreen()),
        if (role?.canManageStaff ?? false)
          const _Place('Staff', Icons.badge_outlined, StaffScreen()),
        if (role?.canChangeSettings ?? false) ...[
          const _Place('Settings', Icons.settings_outlined, SettingsScreen()),
          // Practice has no records worth keeping.
          if (!ref.watch(practiceProvider).isOn)
            const _Place('Backups', Icons.backup_outlined, BackupScreen()),
        ],
        const _Place('Help', Icons.help_outline, HelpScreen()),
      ],
    };

    return Dialog(
      insetPadding: const EdgeInsets.all(NahumSpace.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NahumSpace.lg,
                NahumSpace.md,
                NahumSpace.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      me == null ? '' : '${me.name}  ·  ${me.role.label}',
                      style: text.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: NahumSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final MapEntry(key: name, value: places)
                        in groups.entries) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          NahumSpace.sm,
                          NahumSpace.sm,
                          NahumSpace.sm,
                          NahumSpace.xs,
                        ),
                        child: Text(name, style: text.titleSmall),
                      ),
                      _Tiles(places: places),
                    ],
                  ],
                ),
              ),
            ),
            // Always in view, however many places there are.
            Padding(
              padding: const EdgeInsets.all(NahumSpace.md),
              child: Row(
                children: [
                  if (!dayClosed && (role?.canCloseDay ?? false)) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.pop(context, const ClosingScreen()),
                        icon: const Icon(Icons.nightlight_outlined),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Close the day'),
                        ),
                      ),
                    ),
                    const SizedBox(width: NahumSpace.sm),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ref.read(currentStaffProvider.notifier).lock();
                      },
                      icon: const Icon(Icons.lock_outline),
                      label: const Text('Lock'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Place {
  const _Place(this.label, this.icon, this.screen, {this.note});

  final String label;
  final IconData icon;
  final Widget screen;

  /// Something waiting there, e.g. "2 today".
  final String? note;
}

class _Tiles extends StatelessWidget {
  const _Tiles({required this.places});

  final List<_Place> places;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // Large text gets fewer, wider tiles.
    final wide = MediaQuery.textScalerOf(context).scale(100);
    return LayoutBuilder(
      builder: (context, box) {
        final columns = (box.maxWidth / wide).floor().clamp(2, 6);
        final width = box.maxWidth / columns;
        return Wrap(
          children: [
            for (final p in places)
              SizedBox(
                width: width,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pop(context, p.screen),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: NahumSpace.sm,
                      horizontal: 2,
                    ),
                    child: Column(
                      children: [
                        Icon(p.icon, color: scheme.primary, size: 28),
                        const SizedBox(height: NahumSpace.xs),
                        // One long word shrinks rather than breaking.
                        if (p.label.contains(' '))
                          Text(
                            p.label,
                            style: text.labelLarge,
                            textAlign: TextAlign.center,
                          )
                        else
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(p.label, style: text.labelLarge),
                          ),
                        if (p.note != null)
                          Text(
                            p.note!,
                            style: text.bodySmall!.copyWith(
                              color: scheme.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
