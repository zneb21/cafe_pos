import 'package:flutter/material.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/problem_log.dart';
import '../../data/store/protection.dart';
import 'recovery_code_form.dart';

/// Shown instead of the register when the records on this device are
/// encrypted and the key for them is gone, for example after moving the
/// files to another Windows account.
class LockedStoreScreen extends StatefulWidget {
  const LockedStoreScreen({
    super.key,
    required this.onCode,
    required this.onStartEmpty,
  });

  /// Opens the records with the code; throws [WrongCode].
  final Future<void> Function(String code) onCode;
  final Future<void> Function() onStartEmpty;

  @override
  State<LockedStoreScreen> createState() => _LockedStoreScreenState();
}

class _LockedStoreScreenState extends State<LockedStoreScreen> {
  final _code = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    String? error;
    try {
      await work();
    } on WrongCode {
      error = 'That is not the recovery code. Check it against your paper.';
    } catch (e, s) {
      ProblemLog.add(e, s);
      error = 'That did not work. Nothing was changed.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _startEmpty() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start with an empty register?'),
        content: const Text(
          'Do this only if the recovery code is lost. The locked records '
          'are kept on this device but cannot be read. You can restore an '
          'older, unlocked backup afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Start empty'),
          ),
        ],
      ),
    );
    if (ok == true) await _run(widget.onStartEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ready = CodeField.complete(_code.text) && !_busy;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(NahumSpace.lg),
            children: [
              Text('The records are locked', style: text.headlineMedium),
              const SizedBox(height: NahumSpace.md),
              Text(
                'Everything is still here, but this device no longer has the '
                'key to open it. Type the recovery code you wrote down.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: NahumSpace.lg),
              CodeField(
                controller: _code,
                errorText: _error,
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) {
                  if (ready) _run(() => widget.onCode(_code.text));
                },
              ),
              const SizedBox(height: NahumSpace.md),
              FilledButton(
                onPressed: ready
                    ? () => _run(() => widget.onCode(_code.text))
                    : null,
                child: const Text('Open the records'),
              ),
              const SizedBox(height: NahumSpace.lg),
              TextButton(
                onPressed: _busy ? null : _startEmpty,
                child: const Text('I lost the code'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
