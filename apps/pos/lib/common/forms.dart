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
    this.maxWidth = 640,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? bottom;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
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
