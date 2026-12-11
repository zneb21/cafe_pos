import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'cart.dart';
import 'menu_provider.dart';
import 'widgets/cart_panel.dart';
import 'widgets/item_builder_sheet.dart';
import 'widgets/menu_browser.dart';
import 'widgets/pay_sheet.dart';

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
        child: menu.when(
          data: (catalog) => _RegisterLayout(catalog: catalog),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load the menu.\n$e')),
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
    if (line != null) ref.read(cartProvider.notifier).add(line);
  }

  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider);
    final result = await showPaySheet(context, due: cart.total);
    if (result == null || !context.mounted) return;
    final change = result.received - cart.total;
    ref.read(cartProvider.notifier).completeSale();
    await showDialog<void>(
      context: context,
      builder: (_) => _SaleDoneDialog(
        orderNumber: cart.orderNumber,
        change: change,
        tender: result.tender.label,
      ),
    );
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
    );
    final cartPanel = Material(
      color: scheme.surface,
      child: CartPanel(onPay: () => _pay(context, ref)),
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
                const _SearchBar(),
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

    return Column(
      children: [
        const Row(
          children: [
            _Brand(compact: true),
            Expanded(child: _SearchBar()),
          ],
        ),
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

class _SaleDoneDialog extends StatelessWidget {
  const _SaleDoneDialog({
    required this.orderNumber,
    required this.change,
    required this.tender,
  });

  final int orderNumber;
  final Money change;
  final String tender;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text('Order #$orderNumber paid', style: text.headlineMedium),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!change.isZero) ...[
            Text('Give change', style: text.titleMedium),
            Text(
              change.format(),
              style: text.displaySmall!.tabular.copyWith(
                color: scheme.secondary,
              ),
            ),
            const SizedBox(height: NahumSpace.md),
          ] else
            Text('Paid by $tender.', style: text.bodyLarge),
          const SizedBox(height: NahumSpace.sm),
          Text(
            'Salamat, Nahuman!',
            style: TextStyle(
              fontFamily: 'packages/${NahumFonts.package}/${NahumFonts.hand}',
              fontSize: 22,
              color: scheme.primary,
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Next order'),
        ),
      ],
    );
  }
}
