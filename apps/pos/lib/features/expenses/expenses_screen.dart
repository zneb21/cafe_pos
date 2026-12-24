import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/day_choice.dart';
import '../../common/format.dart';
import 'expense_providers.dart';
import '../../common/problem.dart';

/// What the café spent, day by day. Cash taken from the drawer lowers
/// the cash expected at closing.
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(expensesProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const _ExpenseDialog(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: NahumSpace.sm),
                child: DayPickerBar(provider: expensesDayProvider),
              ),
              Expanded(
                child: expenses.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, s) => LoadProblem(
                    'Could not load expenses.',
                    error: e,
                    stack: s,
                    onRetry: () => ref.invalidate(expensesProvider),
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(NahumSpace.lg),
                          child: Text(
                            'No expenses this day.\nAdd ice, milk runs, '
                            'bills or repairs here.',
                            textAlign: TextAlign.center,
                            style: text.bodyLarge!.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }
                    final total = Money.sum(list.map((e) => e.amount));
                    final drawer = Money.sum(
                      list.where((e) => e.fromDrawer).map((e) => e.amount),
                    );
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        NahumSpace.md,
                        0,
                        NahumSpace.md,
                        96,
                      ),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Spent', style: text.titleLarge),
                            ),
                            Text(
                              total.format(),
                              style: text.titleLarge!.tabular,
                            ),
                          ],
                        ),
                        if (!drawer.isZero)
                          Text(
                            '${drawer.format()} of it from the cash drawer',
                            style: text.bodyMedium!.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(height: NahumSpace.sm),
                        for (final e in list)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(e.description),
                            subtitle: Text(
                              [
                                formatTime(e.at),
                                e.category.label,
                                if (e.fromDrawer) 'From the drawer',
                              ].join('  ·  '),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  e.amount.format(),
                                  style: text.titleMedium!.tabular,
                                ),
                                IconButton(
                                  tooltip: 'Remove ${e.description}',
                                  onPressed: () => _remove(context, ref, e),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Expense e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${e.description}?'),
        content: Text(
          '${e.amount.format()} comes off this day\'s expenses'
          '${e.fromDrawer ? ' and goes back into the expected cash' : ''}. '
          'It is noted in Activity.',
        ),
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
    if (ok == true) await ref.read(expenseActionsProvider).remove(e);
  }
}

class _ExpenseDialog extends ConsumerStatefulWidget {
  const _ExpenseDialog();

  @override
  ConsumerState<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends ConsumerState<_ExpenseDialog> {
  final _description = TextEditingController();
  final _amount = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.ingredients;
  bool _fromDrawer = true;
  bool _saving = false;

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  Money? get _parsed {
    final m = parsePesos(_amount.text);
    return m == null || m.isZero ? null : m;
  }

  bool get _ready => _description.text.trim().isNotEmpty && _parsed != null;

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(expenseActionsProvider)
        .add(
          category: _category,
          description: _description.text,
          amount: _parsed!,
          fromDrawer: _fromDrawer,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add expense'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final c in ExpenseCategory.values)
                    ChoiceChip(
                      label: Text(c.label),
                      selected: _category == c,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _description,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'What was it for?',
                  hintText: 'e.g. 2 bags of ice',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₱ ',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Paid from the cash drawer'),
                subtitle: const Text('Lowers the cash expected at closing.'),
                value: _fromDrawer,
                onChanged: (v) => setState(() => _fromDrawer = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _ready && !_saving ? _save : null,
          child: const Text('Save expense'),
        ),
      ],
    );
  }
}
