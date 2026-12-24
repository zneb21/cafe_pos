import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/problem_log.dart';
import 'stock_fields.dart';
import 'stock_providers.dart';

/// Adds or changes one ingredient, and shows its prices and movements.
class IngredientScreen extends ConsumerStatefulWidget {
  const IngredientScreen({super.key, this.id});

  final String? id;

  @override
  ConsumerState<IngredientScreen> createState() => _IngredientScreenState();
}

class _IngredientScreenState extends ConsumerState<IngredientScreen> {
  late final RecipeBook _book =
      ref.read(recipeBookProvider).value ?? const RecipeBook();
  late final Ingredient? _old = _book.ingredients[widget.id];
  late StockUnit _unit = _old?.unit ?? StockUnit.gram;
  late final _name = TextEditingController(text: _old?.name);
  late final _packName = TextEditingController(text: _old?.packName);
  late final _packSize = _amount(_old?.packSize);
  late final _low = _amount(_old?.lowAt);
  late final _target = _amount(_old?.target);
  final _onHand = TextEditingController();
  late final _price = TextEditingController(text: _oldPrice);
  late String? _supplierId = _old?.supplierId;
  late bool _stopSelling = _old?.autoSoldOut ?? false;
  late bool _madeHere = _old?.batch != null;
  late final _makes = _amount(_old?.batch?.makes);
  late final List<PartRow> _parts = [
    for (final p in _old?.batch?.parts ?? const <RecipePart>[])
      PartRow.of(p, _book),
  ];
  String? _error;

  TextEditingController _amount(int? amount) => TextEditingController(
    text: amount == null ? '' : amountText(_unit, amount),
  );

  /// What the price field is for: one pack, or a plain kilo, litre, piece.
  int get _priceFor {
    final pack = _unit.parse(_packSize.text);
    if (pack != null && pack > 0) return pack;
    return _unit == StockUnit.piece ? StockUnit.one : 1000 * StockUnit.one;
  }

  String get _oldPrice {
    final each = _old?.costOf(_old.packSize ?? _priceFor);
    if (each == null) return '';
    return (each.centavos / 100).toStringAsFixed(2);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _packName,
      _packSize,
      _low,
      _target,
      _onHand,
      _price,
      _makes,
    ]) {
      c.dispose();
    }
    for (final p in _parts) {
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    String? problem;
    int? amount(TextEditingController c, String what) {
      final typed = c.text.trim();
      if (typed.isEmpty) return null;
      final value = _unit.parse(typed);
      if (value == null) problem ??= 'Check the amount in "$what".';
      return value;
    }

    if (_name.text.trim().isEmpty) problem = 'Give it a name.';
    final pack = amount(_packSize, 'How much is in one');
    final low = amount(_low, 'Warn me at');
    final target = amount(_target, 'Stock up to');
    final onHand = amount(_onHand, 'On the shelf now');
    final makes = _madeHere ? amount(_makes, 'One batch makes') : null;
    final parts = _madeHere ? readParts(_parts, _book) : const <RecipePart>[];
    if (_madeHere && (makes == null || makes == 0 || parts == null)) {
      problem ??= 'Say how much a batch makes and what goes into it.';
    }
    var cost = _old?.cost;
    // Only a price that was changed here replaces the average.
    if (_price.text.trim() != _oldPrice) {
      final typed = parsePesos(_price.text);
      if (_price.text.trim().isNotEmpty && typed == null) {
        problem ??= 'Check the price.';
      }
      cost = typed?.scale(1000 * StockUnit.one, _priceFor);
    }
    if (problem != null) return setState(() => _error = problem);
    final name = _name.text.trim();
    try {
      await ref
          .read(stockActionsProvider)
          .saveIngredient(
            Ingredient(
              id: _old?.id ?? _newId(name),
              name: name,
              unit: _unit,
              packName: _packName.text.trim(),
              packSize: pack == 0 ? null : pack,
              supplierId: _supplierId,
              lowAt: low,
              target: target,
              autoSoldOut: _stopSelling,
              onHand: onHand ?? 0,
              cost: cost,
              batch: _madeHere
                  ? BatchRecipe(makes: makes!, parts: parts!)
                  : null,
            ),
            before: _old,
          );
      if (mounted) Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) setState(() => _error = 'Not saved. Try again.');
    }
  }

  /// The time keeps it apart from one removed earlier, whose history stays.
  String _newId(String name) =>
      '${slugId(name, const [])}-'
      '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

  Future<void> _remove() async {
    final old = _old!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${old.name}?'),
        content: const Text('Its history stays in the stock reports.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(stockActionsProvider).removeIngredient(old);
      if (mounted) Navigator.pop(context);
    } on StateError catch (e) {
      if (mounted) {
        setState(() => _error = '${e.message}. Take it out of those first.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final suppliers = ref.watch(suppliersProvider).value ?? const <Supplier>[];
    final old = _old;
    const gap = SizedBox(height: NahumSpace.md);
    const section = SizedBox(height: NahumSpace.lg);
    void changed() => setState(() {});
    final pack = _packName.text.trim().isEmpty
        ? _unit.format(_priceFor)
        : _packName.text.trim();
    return StockPage(
      title: old == null ? 'Add ingredient' : old.name,
      actions: [
        if (old != null)
          IconButton(
            tooltip: 'Remove ingredient',
            onPressed: _remove,
            icon: const Icon(Icons.delete_outline),
          ),
        BarSave(onPressed: _save),
      ],
      children: [
        if (_error != null) ...[
          Text(_error!, style: text.bodyLarge!.copyWith(color: scheme.error)),
          gap,
        ],
        if (old != null) ...[
          Row(
            children: [
              Expanded(child: Text('On the shelf', style: text.titleLarge)),
              Text(
                old.unit.format(old.onHand),
                style: text.titleLarge!.tabular,
              ),
            ],
          ),
          gap,
        ],
        TextField(
          controller: _name,
          autofocus: old == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
        ),
        gap,
        if (old == null) ...[
          Wrap(
            spacing: NahumSpace.sm,
            children: [
              for (final (unit, label) in const [
                (StockUnit.gram, 'By weight (g, kg)'),
                (StockUnit.milliliter, 'By volume (ml, L)'),
                (StockUnit.piece, 'By piece'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _unit == unit,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _unit = unit),
                ),
            ],
          ),
          gap,
          AmountField(
            controller: _onHand,
            unit: _unit,
            label: 'On the shelf now',
            onChanged: changed,
          ),
        ],
        section,
        Text('Buying it', style: text.titleMedium),
        const SizedBox(height: NahumSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _packName,
                decoration: const InputDecoration(
                  labelText: 'Comes in (optional)',
                  hintText: 'e.g. 1 L carton',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => changed(),
              ),
            ),
            const SizedBox(width: NahumSpace.sm),
            Expanded(
              child: AmountField(
                controller: _packSize,
                unit: _unit,
                label: 'How much is in one',
                onChanged: changed,
              ),
            ),
          ],
        ),
        gap,
        PesoField(
          controller: _price,
          label: 'Price of $pack',
          helper: old == null
              ? 'Deliveries keep this up to date.'
              : 'The average of what is on the shelf. Deliveries keep it up '
                    'to date.',
        ),
        if (suppliers.isNotEmpty) ...[
          gap,
          DropdownMenu<String?>(
            initialSelection: _supplierId,
            expandedInsets: EdgeInsets.zero,
            label: const Text('Supplier'),
            onSelected: (v) => _supplierId = v,
            dropdownMenuEntries: [
              const DropdownMenuEntry(value: null, label: 'Anywhere'),
              for (final s in suppliers)
                DropdownMenuEntry(value: s.id, label: s.name),
            ],
          ),
        ],
        section,
        Text('Running out', style: text.titleMedium),
        const SizedBox(height: NahumSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AmountField(
                controller: _low,
                unit: _unit,
                label: 'Warn me at',
                onChanged: changed,
              ),
            ),
            const SizedBox(width: NahumSpace.sm),
            Expanded(
              child: AmountField(
                controller: _target,
                unit: _unit,
                label: 'Stock up to',
                onChanged: changed,
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Stop selling when it runs out'),
          subtitle: const Text(
            'Drinks that need it show as sold out. Use it only for things '
            'you count often.',
          ),
          value: _stopSelling,
          onChanged: (v) => setState(() => _stopSelling = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('We make it here'),
          subtitle: const Text('Like cold brew or syrup, a batch at a time.'),
          value: _madeHere,
          onChanged: (v) => setState(() => _madeHere = v),
        ),
        if (_madeHere) ...[
          const SizedBox(height: NahumSpace.sm),
          AmountField(
            controller: _makes,
            unit: _unit,
            label: 'One batch makes',
            onChanged: changed,
          ),
          PartsEditor(
            rows: _parts,
            book: _book,
            except: old?.id,
            onChanged: changed,
          ),
        ],
        if (old != null) ...[section, _History(old)],
      ],
    );
  }
}

class _History extends ConsumerWidget {
  const _History(this.of);

  final Ingredient of;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final prices = ref.watch(priceHistoryProvider(of.id)).value ?? const [];
    final moves = ref.watch(stockHistoryProvider(of.id)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (prices.isNotEmpty) ...[
          Text('What it cost', style: text.titleMedium),
          for (final (i, p) in prices.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(priceText(of.unit, p.cost)),
              subtitle: Text(
                [
                  formatDay(p.at),
                  of.unit.format(p.amount),
                  ?p.supplier,
                ].join('  ·  '),
              ),
              trailing: i + 1 < prices.length
                  ? _Change(from: prices[i + 1].cost, to: p.cost)
                  : null,
            ),
          const SizedBox(height: NahumSpace.lg),
        ],
        if (moves.isNotEmpty) ...[
          Text('Ins and outs', style: text.titleMedium),
          for (final m in moves)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(m.kind.label),
              subtitle: Text([formatDay(m.at), ?m.reason].join('  ·  ')),
              trailing: Text(
                '${m.amount > 0 ? '+' : ''}${of.unit.format(m.amount)}',
                style: text.titleMedium!.tabular,
              ),
            ),
        ],
      ],
    );
  }
}

/// How a price moved since the delivery before.
class _Change extends StatelessWidget {
  const _Change({required this.from, required this.to});

  final Money from;
  final Money to;

  @override
  Widget build(BuildContext context) {
    if (from.isZero || from == to) return const SizedBox.shrink();
    final percent = ((to - from).centavos * 100 / from.centavos).round();
    if (percent == 0) return const SizedBox.shrink();
    return Text('${percent.abs()}% ${percent > 0 ? 'up' : 'down'}');
  }
}
