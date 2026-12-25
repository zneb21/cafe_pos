import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/problem_log.dart';

/// Too many wrong passwords, and how long until the next try.
String waitText(Duration wait) {
  final s = (wait.inSeconds % 60).toString().padLeft(2, '0');
  return 'Too many tries. Try again in ${wait.inMinutes}:$s.';
}

/// A button at the bottom of the passcode screen.
typedef PasscodeAction = ({String label, VoidCallback onTap});

/// Asks for the password the way a phone does: four dots and round number
/// buttons, on a dark screen at any hour. The last digit sends it.
class PasscodeScreen extends StatefulWidget {
  const PasscodeScreen({
    super.key,
    required this.title,
    required this.onDone,
    this.note,
    this.wait = Duration.zero,
    this.left,
    this.right,
  });

  final String title;

  /// Checks the digits; what to say when they are not accepted, or null.
  final Future<String?> Function(String digits) onDone;

  final String? note;

  /// Nothing can be typed until this is over.
  final Duration wait;

  final PasscodeAction? left;

  /// Shown until something is typed; then it is Delete.
  final PasscodeAction? right;

  @override
  State<PasscodeScreen> createState() => _PasscodeScreenState();
}

class _PasscodeScreenState extends State<PasscodeScreen>
    with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  String _typed = '';
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  Future<void> _type(String digit) async {
    if (_checking || widget.wait > Duration.zero) return;
    setState(() {
      _typed += digit;
      _error = null;
      _checking = _typed.length == pinLength;
    });
    if (!_checking) return;
    String? error;
    try {
      error = await widget.onDone(_typed);
    } catch (e, s) {
      ProblemLog.add(e, s);
      error = 'Something went wrong. Try again.';
    }
    if (!mounted) return;
    setState(() {
      _typed = '';
      _checking = false;
      _error = error;
    });
    if (error == null) return;
    unawaited(HapticFeedback.heavyImpact());
    if (!MediaQuery.disableAnimationsOf(context)) {
      unawaited(_shake.forward(from: 0));
    }
  }

  void _delete() {
    if (_checking || _typed.isEmpty) return;
    setState(() => _typed = _typed.substring(0, _typed.length - 1));
  }

  /// A computer's keyboard works as well as the buttons.
  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _delete();
      return KeyEventResult.handled;
    }
    final c = event.character;
    if (event is KeyDownEvent && c != null && RegExp(r'^\d$').hasMatch(c)) {
      _type(c);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: NahumTheme.nightShift(),
    child: AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Builder(builder: _screen),
    ),
  );

  Widget _screen(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final waiting = widget.wait > Duration.zero;
    final message = waiting ? waitText(widget.wait) : _error ?? widget.note;
    final right = _typed.isEmpty
        ? widget.right
        : (label: 'Delete', onTap: _delete);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, 0.1),
            radius: 0.9,
            colors: [NahumColors.nightRaised, NahumColors.nightBackground],
          ),
        ),
        child: SafeArea(
          child: Focus(
            autofocus: true,
            onKeyEvent: _onKey,
            child: LayoutBuilder(
              builder: (context, box) {
                // As large as fits, like a phone's, and never too small to
                // hit. Below that the screen scrolls.
                final key = math
                    .min((box.maxHeight - 330) / 4, (box.maxWidth - 96) / 3)
                    .clamp(56.0, 92.0);
                final gap = key * 0.24;
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(NahumSpace.md),
                    child: SizedBox(
                      width: key * 3 + gap * 2,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const NahumLogo(height: 64),
                          const SizedBox(height: NahumSpace.lg),
                          Text(
                            widget.title,
                            style: text.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: NahumSpace.md),
                          AnimatedBuilder(
                            animation: _shake,
                            builder: (_, child) => Transform.translate(
                              offset: Offset(
                                math.sin(_shake.value * math.pi * 6) *
                                    12 *
                                    (1 - _shake.value),
                                0,
                              ),
                              child: child,
                            ),
                            child: _Dots(filled: _typed.length),
                          ),
                          const SizedBox(height: NahumSpace.sm),
                          // Always two lines, so the buttons never move
                          // under a finger.
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: Center(
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  message ?? '',
                                  textAlign: TextAlign.center,
                                  style: text.bodyMedium!.copyWith(
                                    color: waiting || _error != null
                                        ? scheme.error
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: NahumSpace.sm),
                          for (final row in const [
                            ['1', '2', '3'],
                            ['4', '5', '6'],
                            ['7', '8', '9'],
                            ['0'],
                          ])
                            Padding(
                              padding: EdgeInsets.only(bottom: gap * 0.7),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: gap,
                                children: [
                                  for (final d in row)
                                    _Key(
                                      digit: d,
                                      size: key,
                                      onTap: waiting ? null : () => _type(d),
                                    ),
                                ],
                              ),
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(child: _Corner(widget.left)),
                              Flexible(child: _Corner(right)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.filled});

  final int filled;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: '$filled of $pinLength digits typed',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: NahumSpace.lg,
        children: [
          for (var i = 0; i < pinLength; i++)
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < filled ? color : null,
                border: Border.all(color: color, width: 1.5),
              ),
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.digit, required this.size, required this.onTap});

  final String digit;
  final double size;
  final VoidCallback? onTap;

  static const _letters = {
    '2': 'ABC',
    '3': 'DEF',
    '4': 'GHI',
    '5': 'JKL',
    '6': 'MNO',
    '7': 'PQRS',
    '8': 'TUV',
    '9': 'WXYZ',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = scheme.onSurface.withValues(alpha: onTap == null ? 0.4 : 1);
    final letters = _letters[digit];
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: digit,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        key: ValueKey('digit-$digit'),
        color: scheme.onSurface.withValues(alpha: 0.13),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          canRequestFocus: false,
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            // The digits are already large; they must stay in the circle.
            child: MediaQuery.withNoTextScaling(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    digit,
                    style: text.headlineMedium!.copyWith(
                      fontFamily: text.bodyLarge!.fontFamily,
                      fontWeight: FontWeight.w400,
                      fontSize: size * 0.42,
                      height: 1.05,
                      color: color,
                    ),
                  ),
                  if (letters != null)
                    Text(
                      letters,
                      style: text.labelSmall!.copyWith(
                        fontSize: size * 0.12,
                        height: 1.1,
                        letterSpacing: 2,
                        color: color,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner(this.action);

  final PasscodeAction? action;

  @override
  Widget build(BuildContext context) {
    final a = action;
    if (a == null) return const SizedBox(height: 48);
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        minimumSize: const Size(64, 48),
      ),
      onPressed: a.onTap,
      child: Text(a.label, textAlign: TextAlign.center),
    );
  }
}

/// Chooses a password by typing it twice.
class NewPasscode extends StatefulWidget {
  const NewPasscode({
    super.key,
    required this.title,
    required this.onChosen,
    this.note,
    this.left,
    this.right,
  });

  final String title;
  final String? note;
  final Future<void> Function(String digits) onChosen;
  final PasscodeAction? left;
  final PasscodeAction? right;

  @override
  State<NewPasscode> createState() => _NewPasscodeState();
}

class _NewPasscodeState extends State<NewPasscode> {
  String? _first;

  Future<String?> _done(String digits) async {
    final first = _first;
    if (first == null) {
      setState(() => _first = digits);
      return null;
    }
    if (digits == first) {
      await widget.onChosen(digits);
      return null;
    }
    setState(() => _first = null);
    return 'Those were different. Start again.';
  }

  @override
  Widget build(BuildContext context) => PasscodeScreen(
    title: _first == null ? widget.title : 'Type it again',
    note: _first == null ? widget.note : null,
    onDone: _done,
    left: widget.left,
    right: widget.right,
  );
}
