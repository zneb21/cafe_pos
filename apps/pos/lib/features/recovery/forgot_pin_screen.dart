import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../staff/passcode_screen.dart';
import 'recovery.dart';
import 'recovery_code_form.dart';

/// Sets a new password with the recovery code.
class ForgotPinScreen extends ConsumerStatefulWidget {
  const ForgotPinScreen({super.key, required this.login});

  final StaffMember login;

  @override
  ConsumerState<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends ConsumerState<ForgotPinScreen> {
  final _code = TextEditingController();
  String? _error;
  bool _busy = false;
  bool _right = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (!CodeField.complete(_code.text) || _busy) return;
    setState(() => _busy = true);
    final ok = await ref.read(recoveryActionsProvider).checkCode(_code.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _right = ok;
      _error = ok
          ? null
          : 'That is not the recovery code. Check it against your paper.';
    });
  }

  Future<void> _reset(String digits) async {
    final navigator = Navigator.of(context);
    final ok = await ref
        .read(recoveryActionsProvider)
        .resetPin(widget.login, _code.text, digits);
    if (ok && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_right) {
      return NewPasscode(
        title: 'New password',
        onChosen: _reset,
        right: (label: 'Cancel', onTap: () => Navigator.pop(context)),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot the password?')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(NahumSpace.lg),
            children: [
              Text(
                'Set a new one with the recovery code written down at setup.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: NahumSpace.md),
              CodeField(
                controller: _code,
                errorText: _error,
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _check(),
              ),
              const SizedBox(height: NahumSpace.lg),
              FilledButton(
                onPressed: CodeField.complete(_code.text) && !_busy
                    ? _check
                    : null,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
