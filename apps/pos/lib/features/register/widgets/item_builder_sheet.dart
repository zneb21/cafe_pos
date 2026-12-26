import 'package:flutter/material.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../menu_admin/menu_photo.dart';
import '../quick_picks.dart';

/// Opens the item builder and returns the configured line, or null if the
/// cashier closed it. [line] is an order line being changed.
Future<OrderLine?> showItemBuilder(
  BuildContext context, {
  required MenuItem item,
  required List<ModifierGroup> groups,
  OrderLine? line,
  Variant? variant,
}) {
  return showModalBottomSheet<OrderLine>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 720),
    builder: (_) =>
        _ItemBuilder(item: item, groups: groups, line: line, variant: variant),
  );
}

class _ItemBuilder extends StatefulWidget {
  const _ItemBuilder({
    required this.item,
    required this.groups,
    this.line,
    this.variant,
  });

  final MenuItem item;
  final List<ModifierGroup> groups;
  final OrderLine? line;
  final Variant? variant;

  @override
  State<_ItemBuilder> createState() => _ItemBuilderState();
}

class _ItemBuilderState extends State<_ItemBuilder> {
  late Variant _variant =
      widget.variant ??
      widget.item.variants
          .where((v) => v.id == widget.line?.variant.id)
          .firstOrNull ??
      widget.item.variants.first;
  late final List<Modifier> _chosen = widget.line == null
      ? []
      : todaysModifiers(widget.line!, widget.groups);
  late int _quantity = widget.line?.quantity ?? 1;
  late final _note = TextEditingController(text: widget.line?.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  List<ModifierGroup> get _groups => [
    for (final g in widget.groups)
      if (g.fits(_variant)) g,
  ];

  /// What was chosen that still fits: no "less ice" on a hot drink.
  List<Modifier> get _fitting => [
    for (final m in _chosen)
      if (_groups.any((g) => g.modifiers.contains(m))) m,
  ];

  OrderLine get _line => OrderLine(
    item: widget.item,
    variant: _variant,
    modifiers: List.unmodifiable(_fitting),
    quantity: _quantity,
    note: _note.text.trim().isEmpty ? null : _note.text.trim(),
  );

  String? get _problem {
    for (final g in _groups) {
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
    final problem = _problem;
    final media = MediaQuery.of(context);
    final pinCups =
        media.size.height - media.viewInsets.bottom >= 640 &&
        media.textScaler.scale(1) <= 1.3;
    final Widget sizes = widget.item.station == Station.bar
        ? _Cups(
            item: widget.item,
            chosen: _variant,
            extras: _fitting,
            onChanged: (v) => setState(() => _variant = v),
          )
        : widget.item.variants.length > 1
        ? Wrap(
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
          )
        : const SizedBox.shrink();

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
          Row(
            children: [
              if (widget.item.photo case final photo?) ...[
                MenuPhoto(photo),
                const SizedBox(width: NahumSpace.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.item.name, style: text.headlineMedium),
                    if (widget.item.allergens case final a? when a.isNotEmpty)
                      Text(
                        'Contains ${allergenWords(a)}',
                        style: text.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: NahumSpace.sm),
          // On a tall enough screen the cups stay in sight, since they show
          // each change below.
          if (pinCups) ...[sizes, const SizedBox(height: NahumSpace.sm)],
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!pinCups) sizes,
                  LayoutBuilder(
                    builder: (context, box) {
                      const gap = NahumSpace.lg;
                      final width = box.maxWidth >= 560
                          ? (box.maxWidth - gap) / 2
                          : box.maxWidth;
                      return Wrap(
                        spacing: gap,
                        children: [
                          for (final g in _groups)
                            SizedBox(
                              width: width,
                              child: _Choices(
                                group: g,
                                chosen: _chosen,
                                onTap: (m) => _toggle(g, m),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: NahumSpace.md),
                  TextField(
                    controller: _note,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: 'e.g. separate the sauce',
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: NahumSpace.md),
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
                  child: Text(
                    problem ??
                        '${widget.line == null ? 'Add' : 'Save'}  ·  '
                            '${_line.total.format()}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One group of extras.
class _Choices extends StatelessWidget {
  const _Choices({
    required this.group,
    required this.chosen,
    required this.onTap,
  });

  final ModifierGroup group;
  final List<Modifier> chosen;
  final void Function(Modifier) onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: NahumSpace.sm),
        Text(
          group.isRequired
              ? '${group.name} (choose)'
              : group.maxSelected > 1
              ? '${group.name} (up to ${group.maxSelected})'
              : group.name,
          style: text.titleSmall,
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final m in group.modifiers)
              FilterChip(
                label: Text(
                  m.price.isZero
                      ? m.name
                      : '${m.name}  +₱${m.price.formatShort()}',
                ),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                showCheckmark: false,
                selected: chosen.contains(m),
                tooltip: m.soldOut ? '${m.name} ran out' : null,
                // One already chosen can still be taken off.
                onSelected: m.soldOut && !chosen.contains(m)
                    ? null
                    : (_) => onTap(m),
              ),
          ],
        ),
      ],
    );
  }
}

/// The sizes as cups, drawn as the drink will be made.
class _Cups extends StatelessWidget {
  const _Cups({
    required this.item,
    required this.chosen,
    required this.extras,
    required this.onChanged,
  });

  final MenuItem item;
  final Variant chosen;
  final List<Modifier> extras;
  final ValueChanged<Variant> onChanged;

  static int _oz(Variant v) =>
      int.tryParse(RegExp(r'(\d+)').firstMatch(v.name)?.group(1) ?? '') ?? 16;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final has = {for (final m in extras) m.id};
    final biggest = item.variants.map(_oz).reduce((a, b) => a > b ? a : b);
    return Wrap(
      spacing: NahumSpace.sm,
      runSpacing: NahumSpace.sm,
      children: [
        for (final v in item.variants)
          Pressable(
            onTap: () => onChanged(v),
            selected: v == chosen,
            semanticLabel: '${v.name}, ${v.price.format()}',
            child: Container(
              width:
                  104 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 2),
              padding: const EdgeInsets.all(NahumSpace.sm),
              decoration: BoxDecoration(
                color: v == chosen
                    ? scheme.surfaceContainerHigh
                    : Colors.transparent,
                borderRadius: const BorderRadius.all(NahumRadius.card),
                border: Border.all(
                  color: v == chosen ? scheme.primary : scheme.outline,
                  width: v == chosen ? 2.5 : 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CupPicture(
                    CupLook.forDrink(
                      item.name,
                      hot: v.isHot,
                      // Sizes differ less than their volume, as cups do.
                      scale: 0.55 + 0.45 * _oz(v) / biggest,
                      ice: v != chosen
                          ? 2
                          : has.contains('no-ice')
                          ? 0
                          : has.contains('less-ice')
                          ? 1
                          : has.contains('extra-ice')
                          ? 3
                          : 2,
                      cream: v == chosen && has.contains('whipped-cream'),
                      pearls: v == chosen && has.contains('sinkers'),
                      shot: v == chosen && has.contains('extra-shot'),
                      biscuit: v == chosen && has.contains('biscoff-biscuit'),
                    ),
                  ),
                  const SizedBox(height: NahumSpace.xs),
                  Text(
                    v.name,
                    style: theme.textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    v.price.format(),
                    style: theme.textTheme.titleSmall!.tabular.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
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
