import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nahum_ui/nahum_ui.dart';

class PesoField extends StatelessWidget {
  const PesoField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 2,
      prefixText: '₱ ',
    ),
    onChanged: (_) => onChanged?.call(),
  );
}

/// A page of stock work: a title, a column of content, one button.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.bottom,
    this.maxWidth = 760,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? bottom;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => KeepTyping(
    child: NahumPage(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Center(
        child: PaperSheet(
          maxWidth: maxWidth,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(NahumSpace.md),
                  children: children,
                ),
              ),
              if (bottom != null)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(NahumSpace.md),
                    child: SizedBox(width: double.infinity, child: bottom),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A quiet line of explanation.
class Hint extends StatelessWidget {
  const Hint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

/// Asks before a page is left with something typed in it that is not saved.
/// Saving closes the page itself, so it is never asked about.
class KeepTyping extends StatefulWidget {
  const KeepTyping({super.key, required this.child});

  final Widget child;

  @override
  State<KeepTyping> createState() => _KeepTypingState();
}

class _KeepTypingState extends State<KeepTyping> {
  /// The fields that were tapped, and what they said before.
  final _before = <TextEditingController, String>{};
  bool _typed = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusMoved);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    for (final field in _before.keys) {
      field.removeListener(_changed);
    }
    super.dispose();
  }

  void _focusMoved() {
    final at = FocusManager.instance.primaryFocus?.context;
    if (at == null || !at.mounted || !mounted) return;
    if (at.findAncestorStateOfType<_KeepTypingState>() != this) return;
    final field = at
        .findAncestorStateOfType<EditableTextState>()
        ?.widget
        .controller;
    if (field == null || _before.containsKey(field)) return;
    _before[field] = field.text;
    field.addListener(_changed);
  }

  void _changed() {
    final typed = _before.entries.any((e) => e.key.text != e.value);
    if (typed != _typed && mounted) setState(() => _typed = typed);
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !_typed,
    onPopInvokedWithResult: (left, _) async {
      if (left) return;
      if (await askToLeave(context) && context.mounted) Navigator.pop(context);
    },
    child: widget.child,
  );
}

/// True when what was typed may be thrown away.
Future<bool> askToLeave(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave without saving?'),
        content: const Text('What you typed here will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay here'),
          ),
        ],
      ),
    ) ??
    false;
