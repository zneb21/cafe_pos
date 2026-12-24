import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/ids.dart';
import 'table_providers.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

/// Adding, renaming and removing tables, area by area.
class FloorPlanScreen extends ConsumerWidget {
  const FloorPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statuses = ref.watch(tableStatusesProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Floor plan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('Add table'),
      ),
      body: statuses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the tables.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(tableStatusesProvider),
        ),
        data: (all) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                NahumSpace.md,
                NahumSpace.md,
                NahumSpace.md,
                96,
              ),
              children: [
                if (all.isEmpty)
                  Text(
                    'Add each table with its name and seats. Study-corner '
                    'tables can have a minimum spend.',
                    style: text.bodyLarge,
                  ),
                for (final area in TableArea.values)
                  if (all.any((s) => s.table.area == area)) ...[
                    const SizedBox(height: NahumSpace.md),
                    Text(area.label, style: text.titleLarge),
                    for (final s in all)
                      if (s.table.area == area)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.table.name),
                          subtitle: Text(
                            [
                              '${s.table.seats} seats',
                              if (s.table.minimumSpend != null)
                                'minimum ${s.table.minimumSpend!.format()}',
                              if (!s.isFree) 'seated now',
                            ].join('  ·  '),
                          ),
                          trailing: const Icon(Icons.edit_outlined),
                          onTap: () => _edit(context, ref, s),
                        ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    TableStatus? status,
  ) => showDialog<void>(
    context: context,
    builder: (_) => _TableDialog(status: status),
  );
}

class _TableDialog extends ConsumerStatefulWidget {
  const _TableDialog({this.status});

  final TableStatus? status;

  @override
  ConsumerState<_TableDialog> createState() => _TableDialogState();
}

class _TableDialogState extends ConsumerState<_TableDialog> {
  CafeTable? get _table => widget.status?.table;
  late final _name = TextEditingController(text: _table?.name);
  late final _minimum = TextEditingController(
    text: _table?.minimumSpend == null
        ? ''
        : (_table!.minimumSpend!.centavos ~/ 100).toString(),
  );
  late TableArea _area = _table?.area ?? TableArea.indoor;
  late int _seats = _table?.seats ?? 2;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _minimum.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final minimum = int.tryParse(_minimum.text);
    try {
      await ref
          .read(tableActionsProvider)
          .save(
            CafeTable(
              id: _table?.id ?? newId(),
              name: _name.text,
              area: _area,
              seats: _seats,
              minimumSpend: minimum == null || minimum == 0
                  ? null
                  : Money.pesos(minimum),
            ),
          );
      if (mounted) Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      setState(() => _error = 'Not saved.');
    }
  }

  Future<void> _remove() async {
    try {
      await ref.read(tableActionsProvider).remove(_table!);
      if (mounted) Navigator.pop(context);
    } on StateError catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(_table == null ? 'Add table' : 'Edit ${_table!.name}'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                autofocus: _table == null,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Table name',
                  hintText: 'e.g. Table 4, Window bar',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: NahumSpace.md),
              Wrap(
                spacing: NahumSpace.sm,
                children: [
                  for (final a in TableArea.values)
                    ChoiceChip(
                      label: Text(a.label),
                      selected: _area == a,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _area = a),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              Row(
                children: [
                  Expanded(child: Text('Seats', style: text.bodyLarge)),
                  IconButton.outlined(
                    tooltip: 'Fewer seats',
                    onPressed: _seats > 1
                        ? () => setState(() => _seats--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '$_seats',
                      textAlign: TextAlign.center,
                      style: text.titleLarge,
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'More seats',
                    onPressed: () => setState(() => _seats++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _minimum,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Minimum spend (optional)',
                  prefixText: '₱ ',
                  helperText: 'For long study sessions',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: NahumSpace.sm),
                Text(
                  _error!,
                  style: text.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (_table != null)
          TextButton(onPressed: _remove, child: const Text('Remove table')),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _name.text.trim().isEmpty ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
