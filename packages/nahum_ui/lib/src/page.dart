import 'package:flutter/material.dart';

import 'look.dart';
import 'tokens.dart';

/// A screen away from the register: the same counter, with its name on a
/// sign at the top. Takes what a [Scaffold] takes.
class NahumPage extends StatelessWidget {
  const NahumPage({
    super.key,
    this.appBar,
    required this.body,
    this.addButton,
    this.bottomNavigationBar,
  });

  final AppBar? appBar;
  final Widget body;

  /// What adds to this page. It has a strip of its own at the bottom, so it
  /// never covers the list.
  final Widget? addButton;
  final Widget? bottomNavigationBar;

  Widget? get _addBar =>
      addButton == null
          ? null
          : SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NahumSpace.md,
                vertical: NahumSpace.sm,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                heightFactor: 1,
                child: addButton,
              ),
            ),
          );

  @override
  Widget build(BuildContext context) {
    final look = NahumLook.of(context);
    final bar = appBar;
    final title = bar?.title;
    return Scaffold(
      backgroundColor: look.counter,
      appBar:
          bar == null
              ? null
              : AppBar(
                backgroundColor: look.board,
                toolbarHeight: 64,
                shape: Border(
                  bottom: BorderSide(color: Theme.of(context).dividerColor),
                ),
                leading: bar.leading,
                automaticallyImplyLeading: bar.automaticallyImplyLeading,
                title:
                    title is Text && title.data != null
                        ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: BoardSign(title.data!, turn: -0.012),
                        )
                        : title,
                actions: bar.actions,
                bottom: bar.bottom,
              ),
      bottomNavigationBar: bottomNavigationBar ?? _addBar,
      body: PaperGrain(child: body),
    );
  }
}

/// A sheet of paper lying on the counter, for lists and forms. It is as
/// tall as the space it gets and never wider than [maxWidth].
class PaperSheet extends StatelessWidget {
  const PaperSheet({super.key, required this.child, this.maxWidth = 760});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final edge =
        MediaQuery.sizeOf(context).width < 600 ? NahumSpace.sm : NahumSpace.md;
    return Padding(
      padding: EdgeInsets.fromLTRB(edge, edge, edge, 0),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: _Paper(
          radius: const BorderRadius.vertical(top: NahumRadius.card),
          child: child,
        ),
      ),
    );
  }
}

/// One subject on its own piece of paper, only as tall as what is on it.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(NahumSpace.md),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => _Paper(
    radius: const BorderRadius.all(NahumRadius.card),
    child: Padding(padding: padding, child: child),
  );
}

class _Paper extends StatelessWidget {
  const _Paper({required this.radius, required this.child});

  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final look = NahumLook.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(color: look.boardFrame),
        boxShadow: NahumShadows.soft,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: PaperGrain(
            // A card on the paper has to stand out from it.
            child: Theme(
              data: theme.copyWith(
                cardTheme: theme.cardTheme.copyWith(color: look.board),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
