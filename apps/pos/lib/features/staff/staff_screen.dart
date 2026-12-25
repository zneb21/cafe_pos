import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'staff_providers.dart';
import '../../common/problem.dart';

/// The people on the time clock. They all share the café's password.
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
                        m.id == loginOf(list)?.id
                            ? 'Named on every sale'
                            : m.active
                            ? 'Works here'
                            : 'No longer here',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      enabled: true,
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => StaffDialog(
                          member: m,
                          isLogin: m.id == loginOf(list)?.id,
                        ),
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
  const StaffDialog({super.key, this.member, this.isLogin = false});

  final StaffMember? member;

  /// The one the password belongs to, who always stays.
  final bool isLogin;

  @override
  ConsumerState<StaffDialog> createState() => _StaffDialogState();
}

class _StaffDialogState extends ConsumerState<StaffDialog> {
  late final _name = TextEditingController(text: widget.member?.name);
  late bool _active = widget.member?.active ?? true;
  bool _saving = false;

  bool get _isNew => widget.member == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  Future<void> _save() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    final actions = ref.read(staffActionsProvider);
    if (_isNew) {
      await actions.add(_name.text);
    } else {
      await actions.update(
        widget.member!,
        name: _name.text.trim(),
        active: _active,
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
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name'),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
            ),
            if (!_isNew && !widget.isLogin) ...[
              const SizedBox(height: NahumSpace.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Works here'),
                subtitle: const Text('Turn off for someone who has left.'),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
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
