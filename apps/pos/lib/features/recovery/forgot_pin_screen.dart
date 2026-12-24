import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../staff/pin_field.dart';
import 'recovery.dart';
import 'recovery_code_form.dart';

/// Gives an owner a new PIN with the recovery code.
class ForgotPinScreen extends ConsumerStatefulWidget {
  const ForgotPinScreen({super.key, required this.owners});

  final List<StaffMember> owners;

  @override
  ConsumerState<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends ConsumerState<ForgotPinScreen> {
  late StaffMember _who = widget.owners.first;
  final _code = TextEditingController();
  final _pin = TextEditingController();
  final _again = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _pin.dispose();
    _again.dispose();
    super.dispose();
  }

  bool get _valid =>
      CodeField.complete(_code.text) &&
      isValidPin(_pin.text) &&
      _pin.text == _again.text;

  Future<void> _reset() async {
    if (!_valid || _busy) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final ok = await ref
        .read(recoveryActionsProvider)
        .resetPin(_who, _code.text, _pin.text);
    if (!mounted) return;
    if (ok) return navigator.pop();
    setState(() {
      _busy = false;
      _error = 'That is not the recovery code. Check it against your paper.';
    });
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: NahumSpace.md);
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot your PIN?')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(NahumSpace.lg),
            children: [
              Text(
                'The owner can set a new PIN with the recovery code written '
                'down at setup. Other staff: ask the owner to change your '
                'PIN in Staff.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              gap,
              if (widget.owners.length > 1) ...[
                Wrap(
                  spacing: NahumSpace.sm,
                  children: [
                    for (final o in widget.owners)
                      ChoiceChip(
                        label: Text(o.name),
                        selected: o.id == _who.id,
                        onSelected: (_) => setState(() => _who = o),
                      ),
                  ],
                ),
                gap,
              ],
              CodeField(
                controller: _code,
                errorText: _error,
                onChanged: (_) => setState(() => _error = null),
              ),
              gap,
              PinField(
                controller: _pin,
                label: 'New PIN (4 to 6 digits)',
                onChanged: (_) => setState(() {}),
              ),
              gap,
              PinField(
                controller: _again,
                label: 'New PIN again',
                errorText: _again.text.isNotEmpty && _again.text != _pin.text
                    ? 'The PINs are different.'
                    : null,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _reset(),
              ),
              const SizedBox(height: NahumSpace.lg),
              FilledButton(
                onPressed: _valid && !_busy ? _reset : null,
                child: const Text('Set the new PIN'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
