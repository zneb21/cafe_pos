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

/// Every part of the app on one page, in three groups, each with what it
/// is for. Each person sees only what their role can use. After closing,
/// the parts that take or give money are left out, so the count stays true.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key, this.dayClosed = false});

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
            'Who is seated, and for how long',
            Icons.table_restaurant_outlined,
            TablesScreen(),
          ),
          const _Place(
            'Orders',
            'Find, refund or cancel a past order',
            Icons.history,
            HistoryScreen(),
          ),
          const _Place(
            'Unpaid orders',
            'Collect what people still owe',
            Icons.receipt_long_outlined,
            UnpaidScreen(),
          ),
          const _Place(
            'Customers',
            'Regulars, stamps, accounts, vouchers',
            Icons.people_outline,
            CustomersScreen(),
          ),
          _Place(
            'Cakes',
            'Custom cakes and their deposits',
            Icons.cake_outlined,
            const CakesScreen(),
            note: cakes == 0 ? null : '$cakes today',
          ),
          const _Place(
            'Beans & books',
            'Sell bags of beans, sell or lend books',
            Icons.menu_book_outlined,
            ShelfScreen(),
          ),
        ],
      'Money & records': [
        if (money)
          const _Place(
            'Money',
            'The drawer and online payments',
            Icons.payments_outlined,
            MoneyScreen(),
          ),
        if (reports) ...[
          const _Place(
            'Reports',
            'Sales, busy hours and best sellers',
            Icons.insights_outlined,
            ReportsScreen(),
          ),
          const _Place(
            'Story',
            'How the day went, in plain sentences',
            Icons.auto_stories_outlined,
            StoryScreen(),
          ),
          if (!dayClosed)
            const _Place(
              'Expenses',
              'Ice, milk runs, bills and repairs',
              Icons.receipt_outlined,
              ExpensesScreen(),
            ),
        ],
        const _Place(
          'Payment photos',
          'Pictures of GCash and bank receipts',
          Icons.photo_library_outlined,
          PaymentPhotosScreen(),
        ),
        if (money)
          const _Place(
            'Activity',
            'Who cancelled, refunded or changed what',
            Icons.manage_search,
            ActivityScreen(),
          ),
      ],
      'Running the café': [
        if (role?.canUseStock ?? false)
          _Place(
            'Stock',
            'Ingredients, deliveries and recipes',
            Icons.inventory_2_outlined,
            const StockScreen(),
            note: low == 0 ? null : '$low low',
          ),
        if (role?.canEditMenu ?? false)
          const _Place(
            'Menu & prices',
            'Items, sizes, prices and add-ons',
            Icons.restaurant_menu,
            MenuAdminScreen(),
          ),
        const _Place(
          'Time clock',
          'Clock in, breaks and hours worked',
          Icons.schedule,
          HoursScreen(),
        ),
        if (role?.canManageStaff ?? false)
          const _Place(
            'Staff',
            'The people named on sales',
            Icons.badge_outlined,
            StaffScreen(),
          ),
        if (role?.canChangeSettings ?? false) ...[
          const _Place(
            'Settings',
            'Café details, password, look, QR codes',
            Icons.settings_outlined,
            SettingsScreen(),
          ),
          // Practice has no records worth keeping.
          if (!ref.watch(practiceProvider).isOn)
            const _Place(
              'Backups',
              'Keep a safe copy of everything',
              Icons.backup_outlined,
              BackupScreen(),
            ),
        ],
        const _Place(
          'Help',
          'Short answers, practice and the tour',
          Icons.help_outline,
          HelpScreen(),
        ),
      ],
    };

    void open(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));

    return NahumPage(
      appBar: AppBar(
        title: const Text('Everything'),
        automaticallyImplyLeading: dayClosed,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(NahumSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, MapEntry(key: name, value: places))
                    in groups.entries.indexed) ...[
                  if (i > 0) const SizedBox(height: NahumSpace.lg),
                  Text(name, style: text.titleLarge),
                  const SizedBox(height: NahumSpace.sm),
                  _Tiles(places: places, onOpen: open),
                ],
              ],
            ),
          ),
        ),
      ),
      // Always in view, however many places there are.
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Row(
              children: [
                if (!dayClosed && (role?.canCloseDay ?? false)) ...[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => open(const ClosingScreen()),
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
                  child: FilledButton.tonalIcon(
                    onPressed: ref.read(currentStaffProvider.notifier).lock,
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Lock'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Place {
  const _Place(this.label, this.about, this.icon, this.screen, {this.note});

  final String label;

  /// What it is for, in a few words.
  final String about;
  final IconData icon;
  final Widget screen;

  /// Something waiting there, e.g. "2 today".
  final String? note;
}

class _Tiles extends StatelessWidget {
  const _Tiles({required this.places, required this.onOpen});

  final List<_Place> places;
  final ValueChanged<Widget> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Large text gets fewer, wider tiles.
      final least = MediaQuery.textScalerOf(context).scale(250);
      final columns = (box.maxWidth / least).floor().clamp(1, 3);
      return Column(
        children: [
          for (var i = 0; i < places.length; i += columns)
            Padding(
              padding: const EdgeInsets.only(bottom: NahumSpace.sm),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + columns; j++) ...[
                      if (j > i) const SizedBox(width: NahumSpace.sm),
                      Expanded(
                        child: j < places.length
                            ? _Tile(
                                place: places[j],
                                onTap: () => onOpen(places[j].screen),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.place, required this.onTap});

  final _Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return PaperCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: const BorderRadius.all(NahumRadius.small),
                ),
                child: Icon(place.icon, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.label, style: text.titleMedium),
                    Text(
                      place.about,
                      style: text.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (place.note != null)
                      Text(
                        place.note!,
                        style: text.labelMedium!.copyWith(color: scheme.error),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
