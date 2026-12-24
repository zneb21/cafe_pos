import 'package:flutter/material.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../data/problem_log.dart';

/// Shown where something could not be loaded: what happened in plain words
/// and a way to try again. The details go to the problem log.
class LoadProblem extends StatefulWidget {
  const LoadProblem(
    this.message, {
    super.key,
    required this.error,
    this.stack,
    this.onRetry,
  });

  final String message;
  final Object error;
  final StackTrace? stack;
  final VoidCallback? onRetry;

  @override
  State<LoadProblem> createState() => _LoadProblemState();
}

class _LoadProblemState extends State<LoadProblem> {
  @override
  void initState() {
    super.initState();
    ProblemLog.add(widget.error, widget.stack);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (widget.onRetry != null) ...[
              const SizedBox(height: NahumSpace.md),
              OutlinedButton(
                onPressed: widget.onRetry,
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
