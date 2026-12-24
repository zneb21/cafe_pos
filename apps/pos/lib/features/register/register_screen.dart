import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../queue/queue_dock.dart';
import '../queue/queue_screen.dart';
import '../reports/reports_screen.dart';
import '../staff/staff_gate.dart';
import '../tables/tables_screen.dart';
import '../stock/stock_providers.dart';
import '../stock/stock_screen.dart';
import '../staff/staff_providers.dart';
import '../settings/settings_screen.dart';
import '../setup/setup_wizard.dart';
import '../staff/staff_screen.dart';
import '../unpaid/unpaid_screen.dart';
import 'cart.dart';
import 'checkout.dart';
import 'menu_provider.dart';
import 'quick_picks.dart';
import 'widgets/cart_panel.dart';
import 'widgets/item_builder_sheet.dart';
import 'widgets/menu_browser.dart';
import 'widgets/pay_sheet.dart';
import 'widgets/sale_done_dialog.dart';
import 'split_bill_screen.dart';
import '../../common/problem.dart';
import '../../data/device_prefs.dart';
import '../../data/problem_log.dart';

/// The counter register. Three layouts from one screen:
/// desktop (categories | menu | order), tablet (menu | order) and
/// phone (menu with an order bar).
class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider);
    // Selling never waits for stock, nor stops if it cannot be read.
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    return Scaffold(
      body: SafeArea(
        child: StaffGate(
          child: SetupGate(
            child: DayGate(
              child: menu.when(
                data: (catalog) =>
                    _RegisterLayout(catalog: book.asSold(catalog)),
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

  /// Adds one at the tapped price. Opens the builder only when the item
  /// has something that must be chosen.
  void _add(
    BuildContext context,
    WidgetRef ref,
    MenuItem item,
    Variant variant,
  ) {
    final mustChoose = catalog
        .groupsFor(item)
        .any((g) => g.isRequired && g.fits(variant));
    if (mustChoose) {
      _customize(context, ref, item, variant: variant);
      return;
    }
    ref
        .read(cartProvider.notifier)
        .add(OrderLine(item: item, variant: variant));
    _suggest(context, ref, item);
  }

  Future<void> _customize(
    BuildContext context,
    WidgetRef ref,
    MenuItem offered, {
    Variant? variant,
  }) async {
    final item = offered.copyWith(
      variants: [
        for (final v in offered.variants)
          if (!v.soldOut) v,
      ],
    );
    final groups = catalog.groupsFor(item);
    // Nothing to change: one tap is enough.
    if (item.variants.length == 1 && groups.isEmpty) {
      ref
          .read(cartProvider.notifier)
          .add(OrderLine(item: item, variant: item.variants.first));
      _suggest(context, ref, item);
      return;
    }
    final line = await showItemBuilder(
      context,
      item: item,
      groups: groups,
      variant: variant,
    );
    if (line == null) return;
    ref.read(cartProvider.notifier).add(line);
    if (context.mounted) _suggest(context, ref, item);
  }

  /// Changes a line on the order. An item since taken off the menu can
  /// still get a note.
  Future<void> _edit(BuildContext context, WidgetRef ref, int index) async {
    final line = ref.read(cartProvider).lines[index];
    final item = catalog.item(line.item.id) ?? line.item;
    final sold = item.variants.any((v) => v.id == line.variant.id)
        ? item
        : line.item;
    final changed = await showItemBuilder(
      context,
      item: sold,
      groups: catalog.item(line.item.id) == null
          ? const []
          : catalog.groupsFor(item),
      line: line,
    );
    if (changed == null) return;
    // The order may have changed while the sheet was open.
    final now = ref.read(cartProvider).lines;
    if (index < now.length && now[index].choiceKey == line.choiceKey) {
      ref.read(cartProvider.notifier).replaceAt(index, changed);
    }
  }

  void _sameAgain(BuildContext context, WidgetRef ref, Order last) {
    final lines = sameAgain(last, catalog);
    for (final l in lines) {
      ref.read(cartProvider.notifier).add(l);
    }
    if (lines.length == last.lines.length) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            lines.isEmpty
                ? 'Nothing from order #${last.number} is on sale now.'
                : 'Some items from order #${last.number} are not on sale now.',
          ),
        ),
      );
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
          onPressed: () => _customize(context, ref, extra),
        ),
      ),
    );
  }

  /// What can be done to an item from the register itself.
  Future<void> _options(
    BuildContext context,
    WidgetRef ref,
    MenuItem item,
  ) async {
    final editor = ref.read(menuEditorProvider);
    final outOfStock = !item.soldOut && item.variants.every((v) => v.soldOut);
    final change = await showDialog<Future<void> Function()>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(item.name),
        children: [
          if (outOfStock)
            const ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: NahumSpace.lg),
              leading: Icon(Icons.inventory_2_outlined),
              title: Text('An ingredient ran out'),
              subtitle: Text(
                'It is back on sale after a delivery or a count under Stock',
              ),
            ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: NahumSpace.lg,
            ),
            leading: Icon(
              item.soldOut ? Icons.check_circle_outline : Icons.block,
            ),
            title: Text(item.soldOut ? 'Back on sale' : 'Sold out today'),
            subtitle: item.soldOut
                ? null
                : const Text('Comes back when the next day is opened'),
            onTap: () => Navigator.pop(
              context,
              () => editor.setSoldOut(item.id, !item.soldOut),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: NahumSpace.lg,
            ),
            leading: Icon(item.favourite ? Icons.star : Icons.star_border),
            title: Text(
              item.favourite ? 'Remove from favourites' : 'Add to favourites',
            ),
            subtitle: const Text('Favourites are on the Quick picks page'),
            onTap: () => Navigator.pop(
              context,
              () => editor.setFavourite(item, !item.favourite),
            ),
          ),
        ],
      ),
    );
    await change?.call();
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
          onEdit: (i) => _edit(context, ref, i),
          onSameAgain: (o) => _sameAgain(context, ref, o),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Keys(
    onSearch: () => ref.read(searchFocusProvider).requestFocus(),
    onEscape: () {
      ref.read(searchQueryProvider.notifier).clear();
      ref.read(searchFocusProvider).unfocus();
    },
    onEnter: () {
      if (!ref.read(cartProvider).isEmpty) _pay(context, ref);
    },
    child: _layout(context, ref),
  );

  Widget _layout(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final board = Padding(
      padding: EdgeInsets.fromLTRB(
        width < 700 ? NahumSpace.sm : NahumSpace.md,
        NahumSpace.sm,
        width < 700 ? NahumSpace.sm : NahumSpace.md,
        width < 700 ? NahumSpace.sm : NahumSpace.md,
      ),
      child: MenuPage(
        catalog: catalog,
        onAdd: (item, v) => _add(context, ref, item, v),
        onCustomize: (item) => _customize(context, ref, item),
        onOptions: (item) => _options(context, ref, item),
      ),
    );
    final cartPanel = Material(
      type: MaterialType.transparency,
      child: CartPanel(
        onPay: () => _pay(context, ref),
        onPayLater: () => _payLater(context, ref),
        onSplit: () => _split(context, ref),
        onEdit: (i) => _edit(context, ref, i),
        onSameAgain: (o) => _sameAgain(context, ref, o),
      ),
    );

    const buttons = [_QueueButton(), _UnpaidButton(), _MenuButton()];
    final search = _SearchBar(
      // Enter picks the first match, so a typed order needs no mouse.
      onSubmitted: (q) {
        final found = catalog.search(q).where((i) => i.canSell).firstOrNull;
        if (found != null) _customize(context, ref, found);
      },
    );
    final docked = width >= queueDockWidth && ref.watch(queueDockedProvider);

    if (width >= queueDockWidth) {
      return Row(
        children: [
          SizedBox(
            width: docked ? 300 : 232,
            child: Column(
              children: [
                const _Brand(),
                Expanded(
                  child: docked
                      ? const QueueDock()
                      : CategoryRail(catalog: catalog),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: search),
                    ...buttons,
                  ],
                ),
                // The queue takes the rail's place, so the categories move
                // above the board.
                if (docked) CategoryChips(catalog: catalog),
                Expanded(child: board),
              ],
            ),
          ),
          SizedBox(width: width >= 1400 ? 400 : 360, child: cartPanel),
        ],
      );
    }

    if (width >= 700) {
      final roomy = width >= 960;
      return Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    const _Brand(compact: true),
                    if (roomy) Expanded(child: search) else const Spacer(),
                    ...buttons,
                  ],
                ),
                if (!roomy) search,
                CategoryChips(catalog: catalog),
                Expanded(child: board),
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
        const Row(children: [_Brand(compact: true), Spacer(), ...buttons]),
        search,
        CategoryChips(catalog: catalog),
        Expanded(child: board),
        CartBar(onOpen: () => _openCart(context, ref)),
      ],
    );
  }
}

/// For counters with a keyboard: `/` searches, Enter pays, Escape leaves
/// the search. Listens to the keyboard itself, because after a tap nothing
/// in particular has the focus. Typing in a field, a focused button and
/// other screens on top are never taken over.
class _Keys extends StatefulWidget {
  const _Keys({
    required this.onSearch,
    required this.onEscape,
    required this.onEnter,
    required this.child,
  });

  final VoidCallback onSearch;
  final VoidCallback onEscape;
  final VoidCallback onEnter;
  final Widget child;

  @override
  State<_Keys> createState() => _KeysState();
}

class _KeysState extends State<_Keys> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final focus = FocusManager.instance.primaryFocus;
    final typing =
        focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
    final key = event.logicalKey;
    if (typing) {
      if (key != LogicalKeyboardKey.escape) return false;
      widget.onEscape();
      return true;
    }
    if (key == LogicalKeyboardKey.slash) {
      widget.onSearch();
      return true;
    }
    final onNothing = focus == null || focus is FocusScopeNode;
    if (key == LogicalKeyboardKey.enter && onNothing) {
      widget.onEnter();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Brand extends StatelessWidget {
  const _Brand({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: NahumSpace.md,
        vertical: compact ? NahumSpace.sm : NahumSpace.md,
      ),
      child: NahumLogo(height: compact ? 40 : 56),
    );
  }
}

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

/// Shows how much is still owed; hidden when everyone has paid.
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
          if (role?.canUseStock ?? false)
            MenuItemButton(
              leadingIcon: const Icon(Icons.inventory_2_outlined),
              onPressed: () => _open(context, const StockScreen()),
              child: const _StockLabel(),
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

/// "Stock", with how many things are running low.
class _StockLabel extends ConsumerWidget {
  const _StockLabel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final low = ref.watch(
      recipeBookProvider.select(
        (b) => b.value?.ingredients.values.where((i) => i.isLow).length ?? 0,
      ),
    );
    return Text(low == 0 ? 'Stock' : 'Stock  ·  $low low');
  }
}

class _SearchBar extends ConsumerStatefulWidget {
  const _SearchBar({this.onSubmitted});

  final ValueChanged<String>? onSubmitted;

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
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          // One thing to a screen reader, not a box inside a button.
          MergeSemantics(
            child: SearchBar(
              controller: _controller,
              focusNode: ref.watch(searchFocusProvider),
              onSubmitted: widget.onSubmitted,
              hintText: 'Search the menu',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              constraints: const BoxConstraints(minHeight: NahumTargets.min),
              onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
            ),
          ),
          if (query.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              onPressed: () => ref.read(searchQueryProvider.notifier).clear(),
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    );
  }
}
