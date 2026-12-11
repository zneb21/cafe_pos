import 'package:flutter/material.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

/// Opens the item builder and returns the configured line, or null if the
/// cashier closed it.
///
/// Kept simple on purpose: the most common size is preselected so a plain
/// drink is one more tap ("Add"); extras stay folded under "Customize".
Future<OrderLine?> showItemBuilder(
  BuildContext context, {
  required MenuItem item,
  required List<ModifierGroup> groups,
}) {
  return showModalBottomSheet<OrderLine>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _ItemBuilder(item: item, groups: groups),
  );
}

class _ItemBuilder extends StatefulWidget {
  const _ItemBuilder({required this.item, required this.groups});

  final MenuItem item;
  final List<ModifierGroup> groups;

  @override
  State<_ItemBuilder> createState() => _ItemBuilderState();
}

class _ItemBuilderState extends State<_ItemBuilder> {
  late Variant _variant = widget.item.variants.first;
  final _chosen = <Modifier>[];
  int _quantity = 1;
  bool _showExtras = false;

  OrderLine get _line => OrderLine(
    item: widget.item,
    variant: _variant,
    modifiers: List.unmodifiable(_chosen),
    quantity: _quantity,
  );

  String? get _problem {
    for (final g in widget.groups) {
      final issue = validateSelection(g, _chosen);
      if (issue != null) return issue;
    }
    return null;
  }

  void _toggle(ModifierGroup group, Modifier m) {
    setState(() {
      if (_chosen.remove(m)) return;
      final inGroup = _chosen.where(group.modifiers.contains).toList();
      // Single-choice groups swap instead of complaining.
      if (group.maxSelected == 1 && inGroup.isNotEmpty) {
        _chosen.remove(inGroup.first);
      } else if (inGroup.length >= group.maxSelected) {
        return;
      }
      _chosen.add(m);
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final hasSizes = widget.item.variants.length > 1;
    final hasExtras = widget.groups.isNotEmpty;
    final problem = _problem;

    return Padding(
      padding: EdgeInsets.only(
        left: NahumSpace.lg,
        right: NahumSpace.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + NahumSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.item.name, style: text.headlineMedium),
          const SizedBox(height: NahumSpace.lg),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasSizes) ...[
                    Text('Size', style: text.titleMedium),
                    const SizedBox(height: NahumSpace.sm),
                    Wrap(
                      spacing: NahumSpace.sm,
                      runSpacing: NahumSpace.sm,
                      children: [
                        for (final v in widget.item.variants)
                          ChoiceChip(
                            label: Text('${v.name}  ${v.price.format()}'),
                            selected: v == _variant,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _variant = v),
                          ),
                      ],
                    ),
                    const SizedBox(height: NahumSpace.lg),
                  ],
                  if (hasExtras)
                    _ExtrasToggle(
                      open: _showExtras,
                      count: _chosen.length,
                      onTap: () => setState(() => _showExtras = !_showExtras),
                    ),
                  AnimatedSize(
                    duration: NahumMotion.medium,
                    curve: NahumMotion.easeOut,
                    alignment: Alignment.topCenter,
                    child: !_showExtras
                        ? const SizedBox(width: double.infinity)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final g in widget.groups) ...[
                                const SizedBox(height: NahumSpace.md),
                                Text(
                                  g.maxSelected > 1
                                      ? '${g.name} (up to ${g.maxSelected})'
                                      : g.name,
                                  style: text.titleSmall,
                                ),
                                const SizedBox(height: NahumSpace.sm),
                                Wrap(
                                  spacing: NahumSpace.sm,
                                  runSpacing: NahumSpace.sm,
                                  children: [
                                    for (final m in g.modifiers)
                                      FilterChip(
                                        label: Text(
                                          '${m.name}  +${m.price.format()}',
                                        ),
                                        selected: _chosen.contains(m),
                                        onSelected: (_) => _toggle(g, m),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: NahumSpace.lg),
          Row(
            children: [
              _QuantityStepper(
                value: _quantity,
                onChanged: (q) => setState(() => _quantity = q),
              ),
              const SizedBox(width: NahumSpace.md),
              Expanded(
                child: FilledButton(
                  onPressed: problem == null
                      ? () => Navigator.pop(context, _line)
                      : null,
                  child: Text(problem ?? 'Add  ·  ${_line.total.format()}'),
                ),
              ),
            ],
          ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(top: NahumSpace.sm),
              child: Text(
                problem,
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExtrasToggle extends StatelessWidget {
  const _ExtrasToggle({
    required this.open,
    required this.count,
    required this.onTap,
  });

  final bool open;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Pressable(
      onTap: onTap,
      semanticLabel: open ? 'Hide extras' : 'Customize',
      borderRadius: const BorderRadius.all(NahumRadius.small),
      child: Container(
        constraints: const BoxConstraints(minHeight: NahumTargets.min),
        padding: const EdgeInsets.symmetric(horizontal: NahumSpace.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: const BorderRadius.all(NahumRadius.small),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                count == 0
                    ? 'Customize (milk, add-ons, extra shot)'
                    : 'Customize · $count added',
                style: text.labelLarge,
              ),
            ),
            AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: NahumMotion.medium,
              child: Icon(Icons.expand_more, color: scheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: 'One less',
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: text.titleLarge!.tabular,
          ),
        ),
        IconButton.outlined(
          tooltip: 'One more',
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
