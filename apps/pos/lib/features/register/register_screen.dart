import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../audit/activity_screen.dart';
import '../backup/backup_screen.dart';
import '../day/closing_screen.dart';
import '../day/day_gate.dart';
import '../expenses/expenses_screen.dart';
import '../history/history_screen.dart';
import '../menu_admin/menu_admin_screen.dart';
import '../money/money_screen.dart';
import '../payments/payment_photos_screen.dart';
import '../queue/queue_providers.dart';
import '../queue/queue_screen.dart';
import '../reports/reports_screen.dart';
import '../staff/staff_gate.dart';
import '../tables/tables_screen.dart';
import '../staff/staff_providers.dart';
import '../settings/settings_screen.dart';
import '../setup/setup_wizard.dart';
import '../staff/staff_screen.dart';
import '../unpaid/unpaid_screen.dart';
import 'cart.dart';
import 'checkout.dart';
import 'menu_provider.dart';
import 'widgets/cart_panel.dart';
import 'widgets/item_builder_sheet.dart';
import 'widgets/menu_browser.dart';
import 'widgets/pay_sheet.dart';
import 'widgets/sale_done_dialog.dart';
import 'split_bill_screen.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

/// The counter register. Three layouts from one screen:
/// desktop (categories | menu | order), tablet (menu | order) and
/// phone (menu with an order bar).
class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider);
    return Scaffold(
      body: SafeArea(
        child: StaffGate(
          child: SetupGate(
            child: DayGate(
              child: menu.when(
                data: (catalog) => _RegisterLayout(catalog: catalog),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => LoadProblem(
                  'Could not load the menu.',
                  error: e,
                  stack: s,
                  onRetry: () => ref.invalidate(menuProvider),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterLayout extends ConsumerWidget {
  const _RegisterLayout({required this.catalog});

  final MenuCatalog catalog;

  Future<void> _pick(BuildContext context, WidgetRef ref, MenuItem item) async {
    final groups = catalog.groupsFor(item);
    final OrderLine? line;
    if (item.variants.length == 1 && groups.isEmpty) {
      line = OrderLine(item: item, variant: item.variants.first);
    } else {
      line = await showItemBuilder(context, item: item, groups: groups);
    }
    if (line == null) return;
    ref.read(cartProvider.notifier).add(line);
    if (context.mounted) _suggest(context, ref, item);
  }

  /// The owner's suggestion for this item, e.g. a biscuit with coffee.
  /// One tap adds it; ignoring it costs nothing.
  void _suggest(BuildContext context, WidgetRef ref, MenuItem item) {
    final id = item.upsellItemId;
    final extra = id == null ? null : catalog.item(id);
    if (extra == null || !extra.canSell) return;
    final prices = extra.variants.map((v) => v.price).toList()..sort();
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Add ${extra.name}, ${prices.first.format()}?'),
        action: SnackBarAction(
          label: 'Add',
          onPressed: () => _pick(context, ref, extra),
        ),
      ),
    );
  }

  Future<void> _toggleSoldOut(
    BuildContext context,
    WidgetRef ref,
    MenuItem item,
  ) async {
    final soldOut = !item.soldOut;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.name),
        content: Text(
          soldOut
              ? 'Mark it sold out for the rest of today? It comes back on '
                    'sale when the next day is opened.'
              : 'Put it back on sale?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(soldOut ? 'Sold out' : 'Back on sale'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(menuEditorProvider).setSoldOut(item.id, soldOut);
  }

  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider);
    final result = await showPaySheet(context, due: cart.total);
    if (result == null || !context.mounted) return;

    final Sale sale;
    try {
      sale = await ref.read(checkoutProvider).sell(cart, result);
    } catch (e, s) {
      ProblemLog.add(e, s);
      // The cart stays as it was, so nothing is lost; try again.
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The sale was not saved. Try again.')),
        );
      }
      return;
    }
    ref.read(cartProvider.notifier).clear();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => SaleDoneDialog(sale: sale),
    );
  }

  /// Saves the order and opens it to be paid part by part.
  Future<void> _split(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider);
    final Order order;
    try {
      order = await ref
          .read(checkoutProvider)
          .saveForLater(
            cart,
            cart.customerName ?? cart.editing?.customerName ?? 'Split bill',
          );
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The order was not saved. Try again.')),
        );
      }
      return;
    }
    ref.read(cartProvider.notifier).clear();
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SplitBillScreen(orderId: order.id),
      ),
    );
  }

  Future<void> _payLater(BuildContext context, WidgetRef ref) async {
    final editing = ref.read(cartProvider).editing;
    // Adding to a saved order keeps its name: no need to ask again.
    final name = editing?.customerName != null
        ? ref.read(cartProvider).customerName ?? editing!.customerName
        : await askPayLaterName(
            context,
            initial: ref.read(cartProvider).customerName,
          );
    if (name == null || !context.mounted) return;
    final cart = ref.read(cartProvider);
    try {
      final order = await ref.read(checkoutProvider).saveForLater(cart, name);
      ref.read(cartProvider.notifier).clear();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order #${order.number} saved for ${order.customerName}. '
            'Find it under Unpaid.',
          ),
        ),
      );
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The order was not saved. Try again.')),
        );
      }
    }
  }

  void _openCart(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => FractionallySizedBox(
        heightFactor: 0.9,
        child: CartPanel(
          onPay: () {
            Navigator.pop(sheet);
            _pay(context, ref);
          },
          onPayLater: () {
            Navigator.pop(sheet);
            _payLater(context, ref);
          },
          onSplit: () {
            Navigator.pop(sheet);
            _split(context, ref);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final scheme = Theme.of(context).colorScheme;
    final grid = ItemGrid(
      catalog: catalog,
      onPick: (item) => _pick(context, ref, item),
      onSoldOut: (item) => _toggleSoldOut(context, ref, item),
    );
    final cartPanel = Material(
      color: scheme.surface,
      child: CartPanel(
        onPay: () => _pay(context, ref),
        onPayLater: () => _payLater(context, ref),
        onSplit: () => _split(context, ref),
      ),
    );

    if (width >= 1100) {
      return Row(
        children: [
          SizedBox(
            width: 240,
            child: Column(
              children: [
                const _Brand(),
                Expanded(child: CategoryRail(catalog: catalog)),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(child: _SearchBar()),
                    _QueueButton(),
                    _UnpaidButton(),
                    _MenuButton(),
                  ],
                ),
                Expanded(child: grid),
              ],
            ),
          ),
          SizedBox(width: 400, child: cartPanel),
        ],
      );
    }

    if (width >= 700) {
      return Row(
        children: [
          Expanded(
            child: Column(
              children: [
                const Row(
                  children: [
                    _Brand(compact: true),
                    Expanded(child: _SearchBar()),
                    _QueueButton(),
                    _UnpaidButton(),
                    _MenuButton(),
                  ],
                ),
                CategoryChips(catalog: catalog),
                Expanded(child: grid),
              ],
            ),
          ),
          SizedBox(width: 340, child: cartPanel),
        ],
      );
    }

    // Phones: the search gets its own row so the buttons never squeeze it.
    return Column(
      children: [
        const Row(
          children: [
            _Brand(compact: true),
            Spacer(),
            _QueueButton(),
            _UnpaidButton(),
            _MenuButton(),
          ],
        ),
        const _SearchBar(),
        CategoryChips(catalog: catalog),
        Expanded(child: grid),
        CartBar(onOpen: () => _openCart(context, ref)),
      ],
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(NahumSpace.md),
      child: Image.asset(
        'assets/images/nahumlogo.webp',
        package: NahumFonts.package,
        height: compact ? 40 : 56,
        semanticLabel: 'Café Nahum',
      ),
    );
  }
}

/// Shows how much is still owed; hidden when everyone has paid.
/// Opens the making queue; the badge counts orders not ready yet.
class _QueueButton extends ConsumerWidget {
  const _QueueButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(prepQueueProvider).value ?? const [];
    final toMake = orders.where((o) => o.prepStage != PrepStage.ready).length;
    final ready = orders.length - toMake;
    return IconButton(
      tooltip: 'Orders queue  ·  $toMake to make, $ready ready',
      icon: Badge(
        isLabelVisible: toMake > 0,
        label: Text('$toMake'),
        child: const Icon(Icons.coffee_maker_outlined),
      ),
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const QueueScreen())),
    );
  }
}

class _UnpaidButton extends ConsumerWidget {
  const _UnpaidButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(unpaidOrdersProvider).value ?? const [];
    if (orders.isEmpty) return const SizedBox.shrink();
    final owed = Money.sum(orders.map((o) => o.balance));
    return IconButton(
      tooltip: 'Unpaid orders  ·  ${owed.format()}',
      icon: Badge(
        label: Text('${orders.length}'),
        child: const Icon(Icons.receipt_long_outlined),
      ),
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const UnpaidScreen())),
    );
  }
}

/// Everything beyond the register, in one menu so the top bar stays calm.
class _MenuButton extends ConsumerWidget {
  const _MenuButton();

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentStaffProvider);
    final role = me?.role;
    return Padding(
      padding: const EdgeInsets.only(right: NahumSpace.sm),
      child: MenuAnchor(
        builder: (context, controller, _) => IconButton(
          tooltip: 'Menu',
          icon: const Icon(Icons.menu),
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
        menuChildren: [
          if (me != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NahumSpace.md,
                NahumSpace.sm,
                NahumSpace.md,
                NahumSpace.sm,
              ),
              child: Text(
                '${me.name}  ·  ${me.role.label}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.table_restaurant_outlined),
            onPressed: () => _open(context, const TablesScreen()),
            child: const Text('Tables'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.history),
            onPressed: () => _open(context, const HistoryScreen()),
            child: const Text('Orders'),
          ),
          if (role?.canSeeMoney ?? false)
            MenuItemButton(
              leadingIcon: const Icon(Icons.payments_outlined),
              onPressed: () => _open(context, const MoneyScreen()),
              child: const Text('Money'),
            ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => _open(context, const UnpaidScreen()),
            child: const Text('Unpaid orders'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.photo_library_outlined),
            onPressed: () => _open(context, const PaymentPhotosScreen()),
            child: const Text('Payment photos'),
          ),
          if (role?.canSeeReports ?? false) ...[
            MenuItemButton(
              leadingIcon: const Icon(Icons.insights_outlined),
              onPressed: () => _open(context, const ReportsScreen()),
              child: const Text('Reports'),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.receipt_outlined),
              onPressed: () => _open(context, const ExpensesScreen()),
              child: const Text('Expenses'),
            ),
          ],
          if (role?.canSeeMoney ?? false)
            MenuItemButton(
              leadingIcon: const Icon(Icons.manage_search),
              onPressed: () => _open(context, const ActivityScreen()),
              child: const Text('Activity'),
            ),
          if (role?.canEditMenu ?? false)
            MenuItemButton(
              leadingIcon: const Icon(Icons.restaurant_menu),
              onPressed: () => _open(context, const MenuAdminScreen()),
              child: const Text('Menu'),
            ),
          if (role?.canManageStaff ?? false)
            MenuItemButton(
              leadingIcon: const Icon(Icons.badge_outlined),
              onPressed: () => _open(context, const StaffScreen()),
              child: const Text('Staff'),
            ),
          if (role?.canChangeSettings ?? false) ...[
            MenuItemButton(
              leadingIcon: const Icon(Icons.settings_outlined),
              onPressed: () => _open(context, const SettingsScreen()),
              child: const Text('Settings'),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.backup_outlined),
              onPressed: () => _open(context, const BackupScreen()),
              child: const Text('Backups'),
            ),
          ],
          const Divider(),
          if (role?.canCloseDay ?? false)
            MenuItemButton(
              leadingIcon: const Icon(Icons.nightlight_outlined),
              onPressed: () => _open(context, const ClosingScreen()),
              child: const Text('Close the day'),
            ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.lock_outline),
            onPressed: ref.read(currentStaffProvider.notifier).lock,
            child: const Text('Lock'),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends ConsumerStatefulWidget {
  const _SearchBar();

  @override
  ConsumerState<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends ConsumerState<_SearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(searchQueryProvider, (_, q) {
      if (q.isEmpty && _controller.text.isNotEmpty) _controller.clear();
    });
    final query = ref.watch(searchQueryProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NahumSpace.sm,
        NahumSpace.md,
        NahumSpace.md,
        NahumSpace.sm,
      ),
      child: SearchBar(
        controller: _controller,
        hintText: 'Search the menu',
        leading: const Icon(Icons.search),
        elevation: const WidgetStatePropertyAll(0),
        constraints: const BoxConstraints(minHeight: NahumTargets.min),
        trailing: [
          if (query.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              onPressed: () => ref.read(searchQueryProvider.notifier).clear(),
              icon: const Icon(Icons.close),
            ),
        ],
        onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
      ),
    );
  }
}
