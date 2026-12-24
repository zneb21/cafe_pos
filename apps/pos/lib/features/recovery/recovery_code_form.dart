import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/problem_log.dart';
import '../../data/store/protection.dart';
import 'recovery.dart';

/// Shows a new recovery code once and checks it was written down before
/// it starts to count.
class RecoveryCodeForm extends ConsumerStatefulWidget {
  const RecoveryCodeForm({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<RecoveryCodeForm> createState() => _RecoveryCodeFormState();
}

class _RecoveryCodeFormState extends ConsumerState<RecoveryCodeForm> {
  final _code = Protection.newCode();
  final _check = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _check.dispose();
    super.dispose();
  }

  bool get _matches =>
      Protection.normalized(_check.text) == _code.split('-').last;

  Future<void> _save() async {
    if (!_matches || _saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(recoveryActionsProvider).setCode(_code);
      if (mounted) widget.onDone();
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'The code was not saved. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Write this code on paper and keep it somewhere safe, away from '
          'this device. It is shown only once.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: NahumSpace.md),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outline, width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(NahumSpace.md),
            child: SelectableText(
              _code,
              key: const ValueKey('recovery-code'),
              textAlign: TextAlign.center,
              style: text.headlineSmall!.copyWith(letterSpacing: 1.5),
            ),
          ),
        ),
        const SizedBox(height: NahumSpace.md),
        Text(
          'It sets a new PIN if you forget yours, and opens your backups on '
          'another device. Without it, a backup cannot be opened if this '
          'device is lost. Nobody else has a copy.',
          style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: NahumSpace.md),
        TextField(
          controller: _check,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Last 4 characters, from your paper',
            errorText: _error,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: NahumSpace.md),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _matches && !_saving ? _save : null,
            child: const Text('I wrote it down'),
          ),
        ),
      ],
    );
  }
}

/// Offers a code to an owner whose register has none yet.
class RecoveryOffer extends ConsumerWidget {
  const RecoveryOffer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(NahumSpace.lg),
          children: [
            Text(
              'Your recovery code',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: NahumSpace.md),
            RecoveryCodeForm(onDone: () {}),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: ref.read(recoveryActionsProvider).later,
                child: const Text('Ask me next week'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A new code from Settings.
class NewRecoveryCodeScreen extends StatelessWidget {
  const NewRecoveryCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New recovery code')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(NahumSpace.lg),
            children: [
              RecoveryCodeForm(
                onDone: () {
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Your new recovery code is ready. Copies you already '
                        'saved elsewhere still open with the old one.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A recovery code being typed; capitals and dashes do not matter.
class CodeField extends StatelessWidget {
  const CodeField({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  static bool complete(String text) => Protection.normalized(text).length == 20;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: true,
    autocorrect: false,
    textCapitalization: TextCapitalization.characters,
    decoration: InputDecoration(
      labelText: 'Recovery code',
      hintText: 'XXXX-XXXX-XXXX-XXXX-XXXX',
      errorText: errorText,
      errorMaxLines: 2,
      border: const OutlineInputBorder(),
    ),
    onChanged: onChanged,
    onSubmitted: onSubmitted,
  );
}
