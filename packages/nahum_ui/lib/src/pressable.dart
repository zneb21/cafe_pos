import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Wraps a tappable surface so it presses in slightly (scale 0.96),
/// gives a light haptic tick on phones and tablets, and shows a focus ring
/// for keyboard users. Disabled when [onTap] is null.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.selected,
    this.dimmed = true,
    this.borderRadius = const BorderRadius.all(NahumRadius.card),
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  /// For one of several choices: whether this is the chosen one.
  final bool? selected;

  /// Fade when [onTap] is null.
  final bool dimmed;
  final BorderRadius borderRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _activate() {
    HapticFeedback.selectionClick();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ring = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      // The label says it all; the parts inside would repeat it.
      excludeSemantics: widget.semanticLabel != null,
      onTap: _enabled ? _activate : null,
      onLongPress: widget.onLongPress,
      child: FocusableActionDetector(
        enabled: _enabled,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        mouseCursor:
            _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: _enabled ? _activate : null,
          onLongPress: widget.onLongPress,
          child: AnimatedScale(
            scale: _pressed && !reduceMotion ? NahumMotion.pressScale : 1,
            duration: NahumMotion.fast,
            curve: NahumMotion.easeOut,
            child: AnimatedOpacity(
              opacity: _enabled || !widget.dimmed ? 1 : 0.45,
              duration: NahumMotion.fast,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: widget.borderRadius,
                  border: _focused ? Border.all(color: ring, width: 3) : null,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
