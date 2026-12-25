import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../staff/passcode_screen.dart';
import '../staff/staff_providers.dart';

/// The one password that opens the register.
class PasswordSection extends StatelessWidget {
  const PasswordSection({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Password', style: text.titleLarge),
        const SizedBox(height: NahumSpace.xs),
        Text(
          'Opens the register. Everyone at the café uses the same one, so '
          'change it when someone leaves.',
          style: text.bodyMedium,
        ),
        const SizedBox(height: NahumSpace.sm),
        OutlinedButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final changed = await Navigator.of(context).push(
              MaterialPageRoute<bool>(builder: (_) => const _ChangePassword()),
            );
            if (changed ?? false) {
              messenger.showSnackBar(
                const SnackBar(content: Text('Password changed.')),
              );
            }
          },
          child: const Text('Change the password'),
        ),
      ],
    );
  }
}

class _ChangePassword extends ConsumerStatefulWidget {
  const _ChangePassword();

  @override
  ConsumerState<_ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends ConsumerState<_ChangePassword> {
  bool _known = false;

  /// Checked like unlocking, so guessing here also has to wait.
  Future<String?> _check(String digits) async {
    final me = ref.read(currentStaffProvider);
    if (me == null) return null;
    final failure = await ref
        .read(currentStaffProvider.notifier)
        .signIn(me, digits);
    if (failure == null) {
      if (mounted) setState(() => _known = true);
      return null;
    }
    return failure.wait > Duration.zero
        ? waitText(failure.wait)
        : 'That is not the password now.';
  }

  Future<void> _save(String digits) async {
    final me = ref.read(currentStaffProvider);
    if (me == null) return;
    await ref.read(staffActionsProvider).update(me, pin: digits);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final cancel = (label: 'Cancel', onTap: () => Navigator.pop(context));
    return _known
        ? NewPasscode(
            key: const ValueKey('new'),
            title: 'New password',
            onChosen: _save,
            right: cancel,
          )
        : PasscodeScreen(title: 'Password now', onDone: _check, right: cancel);
  }
}
