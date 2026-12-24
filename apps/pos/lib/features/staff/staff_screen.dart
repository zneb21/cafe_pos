import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'pin_field.dart';
import 'staff_providers.dart';
import '../../common/problem.dart';

/// The owner adds people, sets their role and resets PINs.
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(allStaffProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Staff')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const StaffDialog(),
        ),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add staff'),
      ),
      body: staff.when(
        data: (list) => Center(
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
                for (final m in list)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(m.name.characters.first.toUpperCase()),
                      ),
                      title: Text(m.name),
                      subtitle: Text(
                        m.active ? m.role.label : '${m.role.label}  ·  Off',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      enabled: true,
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => StaffDialog(member: m, all: list),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the staff.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(allStaffProvider),
        ),
      ),
    );
  }
}

/// Adds someone, or edits [member].
class StaffDialog extends ConsumerStatefulWidget {
  const StaffDialog({super.key, this.member, this.all = const []});

  final StaffMember? member;
  final List<StaffMember> all;

  @override
  ConsumerState<StaffDialog> createState() => _StaffDialogState();
}

class _StaffDialogState extends ConsumerState<StaffDialog> {
  final _name = TextEditingController();
  final _pin = TextEditingController();
  late StaffRole _role = widget.member?.role ?? StaffRole.cashier;
  late bool _active = widget.member?.active ?? true;
  bool _saving = false;

  bool get _isNew => widget.member == null;

  /// The last active owner must stay an active owner, or nobody could
  /// manage staff again.
  bool get _isLastOwner =>
      !_isNew &&
      widget.member!.role == StaffRole.owner &&
      widget.member!.active &&
      widget.all.where((m) => m.active && m.role == StaffRole.owner).length ==
          1;

  @override
  void dispose() {
    _name.dispose();
    _pin.dispose();
    super.dispose();
  }

  bool get _valid => _isNew
      ? _name.text.trim().isNotEmpty && isValidPin(_pin.text)
      : _pin.text.isEmpty || isValidPin(_pin.text);

  Future<void> _save() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    final actions = ref.read(staffActionsProvider);
    if (_isNew) {
      await actions.add(_name.text, _role, _pin.text);
    } else {
      await actions.update(
        widget.member!,
        role: _role,
        active: _active,
        pin: _pin.text.isEmpty ? null : _pin.text,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isNew ? 'Add staff' : widget.member!.name),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isNew) ...[
              TextField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: NahumSpace.md),
            ],
            Text('Role', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: NahumSpace.sm),
            Wrap(
              spacing: NahumSpace.sm,
              runSpacing: NahumSpace.sm,
              children: [
                for (final r in StaffRole.values)
                  ChoiceChip(
                    label: Text(r.label),
                    selected: _role == r,
                    showCheckmark: false,
                    onSelected: _isLastOwner && r != StaffRole.owner
                        ? null
                        : (_) => setState(() => _role = r),
                  ),
              ],
            ),
            const SizedBox(height: NahumSpace.md),
            PinField(
              controller: _pin,
              label: _isNew ? 'PIN (4 to 6 digits)' : 'New PIN (optional)',
              onChanged: (_) => setState(() {}),
            ),
            if (!_isNew) ...[
              const SizedBox(height: NahumSpace.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Can sign in'),
                subtitle: Text(
                  _isLastOwner
                      ? 'The only owner always can.'
                      : 'Turn off for someone who has left.',
                ),
                value: _active,
                onChanged: _isLastOwner
                    ? null
                    : (v) => setState(() => _active = v),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _valid && !_saving ? _save : null,
          child: Text(_isNew ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
