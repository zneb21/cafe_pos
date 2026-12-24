import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../data/ids.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../staff/staff_providers.dart';
import 'customer_providers.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Adds or changes a regular. Pops with the saved customer.
class CustomerEditor extends ConsumerStatefulWidget {
  const CustomerEditor({super.key, this.customer, this.name = ''});

  final Customer? customer;

  /// Already typed on the order.
  final String name;

  @override
  ConsumerState<CustomerEditor> createState() => _CustomerEditorState();
}

class _CustomerEditorState extends ConsumerState<CustomerEditor> {
  late final Customer? _old = widget.customer;
  late final _name = TextEditingController(text: _old?.name ?? widget.name);
  late final _phone = TextEditingController(text: _old?.phone);
  late final _allergies = TextEditingController(text: _old?.allergies);
  late final _note = TextEditingController(text: _old?.note);
  late final _limit = TextEditingController(
    text: _old?.creditLimit == null
        ? ''
        : (_old!.creditLimit!.centavos / 100).toStringAsFixed(2),
  );
  late int? _month = _old?.birthday?.month;
  late int? _day = _old?.birthday?.day;
  late bool _canCharge = _old?.canCharge ?? false;
  late bool _agreed = _old != null;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _allergies, _note, _limit]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _daysInMonth =>
      _month == null ? 31 : DateTime(2000, _month! + 1, 0).day;

  bool get _limitOk => _limit.text.trim().isEmpty || _limitValue != null;
  Money? get _limitValue => parsePesos(_limit.text);
  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _agreed &&
      (_month == null) == (_day == null) &&
      (!_canCharge || _limitOk);

  static String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    setState(() => _saving = true);
    final c = Customer(
      id: _old?.id ?? newId(),
      name: _name.text,
      agreedAt: _old?.agreedAt ?? ref.read(clockProvider)(),
      phone: _text(_phone),
      allergies: _text(_allergies),
      note: _text(_note),
      birthday: _month == null ? null : Birthday(_month!, _day!),
      canCharge: _canCharge,
      creditLimit: _canCharge ? _limitValue : null,
    );
    try {
      await ref.read(customerActionsProvider).save(c, before: _old);
      if (mounted) Navigator.pop(context, c);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('They were not saved. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accounts =
        ref.watch(currentStaffProvider)?.role.canManageAccounts ?? false;
    void changed([Object? _]) => setState(() {});

    return FormPage(
      title: _old?.name ?? 'New regular',
      actions: [BarSave(onPressed: _valid && !_saving ? _save : null)],
      children: [
        TextField(
          controller: _name,
          autofocus: _old == null,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
          onChanged: changed,
        ),
        const SizedBox(height: NahumSpace.md),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone (optional)'),
        ),
        const SizedBox(height: NahumSpace.md),
        TextField(
          controller: _allergies,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Allergies (optional)',
            helperText: 'Shown on every order they make',
          ),
        ),
        const SizedBox(height: NahumSpace.md),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        const SizedBox(height: NahumSpace.lg),
        Text('Birthday (optional)', style: text.titleMedium),
        const SizedBox(height: NahumSpace.sm),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int?>(
                initialValue: _month,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Month'),
                items: [
                  const DropdownMenuItem(child: Text('Not known')),
                  for (final (i, m) in _months.indexed)
                    DropdownMenuItem(value: i + 1, child: Text(m)),
                ],
                onChanged: (m) => setState(() {
                  _month = m;
                  _day = m == null ? null : (_day ?? 1).clamp(1, _daysInMonth);
                }),
              ),
            ),
            const SizedBox(width: NahumSpace.sm),
            Expanded(
              child: DropdownButtonFormField<int?>(
                key: ValueKey((_month, _day)),
                initialValue: _day,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Day'),
                items: [
                  for (var d = 1; d <= _daysInMonth; d++)
                    DropdownMenuItem(value: d, child: Text('$d')),
                ],
                onChanged: _month == null
                    ? null
                    : (d) => setState(() => _day = d),
              ),
            ),
          ],
        ),
        const SizedBox(height: NahumSpace.lg),
        if (_old == null)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('They said yes to being saved here'),
            subtitle: const Text(
              'Tell them it stays on this device, and that they can ask to '
              'see it or have it removed.',
            ),
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v ?? false),
          )
        else
          Hint('They agreed to be saved on ${formatDay(_old.agreedAt)}.'),
        if (accounts) ...[
          const SizedBox(height: NahumSpace.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Can charge to an account'),
            subtitle: const Text('For people you trust to pay another day.'),
            value: _canCharge,
            onChanged: (v) => setState(() => _canCharge = v),
          ),
          if (_canCharge)
            PesoField(
              controller: _limit,
              label: 'Most they may owe (optional)',
              helper: 'Leave empty for no limit',
              onChanged: changed,
            ),
        ],
      ],
    );
  }
}
