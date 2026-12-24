import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/forms.dart';
import 'settings_providers.dart';

/// The stamp card and the birthday treat.
class RegularsSection extends ConsumerWidget {
  const RegularsSection({super.key, required this.settings});

  final CafeSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final save = ref.read(settingsActionsProvider).save;
    final needed = settings.stampsNeeded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Regulars', style: Theme.of(context).textTheme.titleLarge),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Stamp card'),
          subtitle: Text(
            needed == 0
                ? 'Off'
                : 'A stamp for each paid drink. After $needed, one is free.',
          ),
          value: needed > 0,
          onChanged: (on) => save(settings.copyWith(stampsNeeded: on ? 9 : 0)),
        ),
        if (needed > 0)
          Wrap(
            spacing: NahumSpace.sm,
            runSpacing: NahumSpace.sm,
            children: [
              for (final n in const [5, 6, 7, 8, 9, 10, 12])
                ChoiceChip(
                  label: Text('$n'),
                  tooltip: '$n stamps for a free drink',
                  selected: n == needed,
                  showCheckmark: false,
                  onSelected: (_) => save(settings.copyWith(stampsNeeded: n)),
                ),
            ],
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Birthday treat'),
          subtitle: const Text(
            'One free drink a year, within three days of their birthday.',
          ),
          value: settings.birthdayTreat,
          onChanged: (on) => save(settings.copyWith(birthdayTreat: on)),
        ),
      ],
    );
  }
}

/// Foodpanda and the like: on or off, how much higher their prices are,
/// and what they keep.
class DeliverySection extends ConsumerWidget {
  const DeliverySection({super.key, required this.settings});

  final CafeSettings settings;

  Future<void> _save(WidgetRef ref, DeliveryApp app) => ref
      .read(settingsActionsProvider)
      .save(
        settings.copyWith(
          deliveryApps: [
            for (final a in settings.deliveryApps) a.name == app.name ? app : a,
          ],
        ),
      );

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    DeliveryApp app,
  ) async {
    final changed = await showDialog<DeliveryApp>(
      context: context,
      builder: (_) => _AppDialog(app: app),
    );
    if (changed != null) await _save(ref, changed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Delivery apps', style: Theme.of(context).textTheme.titleLarge),
        const Hint(
          'Choose one as the order type on the register, and the menu shows '
          'its prices.',
        ),
        for (final a in settings.deliveryApps)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(a.name),
            subtitle: Text(
              a.enabled
                  ? 'Prices ${percentText(a.markup)} higher. It keeps '
                        '${percentText(a.commission)}.'
                  : 'Off',
            ),
            value: a.enabled,
            onChanged: (on) => on
                ? _edit(context, ref, a.copyWith(enabled: true))
                : _save(ref, a.copyWith(enabled: false)),
            secondary: a.enabled
                ? IconButton(
                    tooltip: 'Change ${a.name}',
                    onPressed: () => _edit(context, ref, a),
                    icon: const Icon(Icons.edit_outlined),
                  )
                : null,
          ),
      ],
    );
  }
}

/// "25%", "2.5%".
String percentText(int basisPoints) {
  final s = (basisPoints / 100).toStringAsFixed(2);
  return '${s.replaceFirst(RegExp(r'\.?0+$'), '')}%';
}

class _AppDialog extends StatefulWidget {
  const _AppDialog({required this.app});

  final DeliveryApp app;

  @override
  State<_AppDialog> createState() => _AppDialogState();
}

class _AppDialogState extends State<_AppDialog> {
  late final _markup = _field(widget.app.markup);
  late final _commission = _field(widget.app.commission);

  static TextEditingController _field(int bp) => TextEditingController(
    text: bp == 0 ? '' : percentText(bp).replaceFirst('%', ''),
  );

  @override
  void dispose() {
    _markup.dispose();
    _commission.dispose();
    super.dispose();
  }

  /// Null when it is not a percentage from 0 to 100.
  static int? _read(TextEditingController c) {
    if (c.text.trim().isEmpty) return 0;
    final v = double.tryParse(c.text.trim());
    return v == null || v < 0 || v > 100 ? null : (v * 100).round();
  }

  Widget _percent(TextEditingController c, String label, String helper) =>
      TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        ],
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          helperMaxLines: 2,
          suffixText: '%',
        ),
        onChanged: (_) => setState(() {}),
      );

  @override
  Widget build(BuildContext context) {
    final markup = _read(_markup);
    final commission = _read(_commission);
    const latte = Money(14000);
    final example = markup == null
        ? ''
        : '${latte.format()} becomes '
              '${widget.app.copyWith(markup: markup).priceOf(latte).format()}';
    return AlertDialog(
      title: Text(widget.app.name),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _percent(_markup, 'Prices are higher by', example),
            const SizedBox(height: NahumSpace.md),
            _percent(
              _commission,
              'The app keeps',
              'Used to estimate what reaches you',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: markup == null || commission == null
              ? null
              : () => Navigator.pop(
                  context,
                  widget.app.copyWith(markup: markup, commission: commission),
                ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
