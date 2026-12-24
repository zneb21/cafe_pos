import 'package:flutter/material.dart';

import 'tokens.dart';

/// The parts of the look Material has no name for: the menu board, its
/// tilted signs, and the paper order slip.
@immutable
class NahumLook extends ThemeExtension<NahumLook> {
  const NahumLook({
    required this.board,
    required this.boardInk,
    required this.boardFrame,
    required this.boardFrameWidth,
    required this.dots,
    required this.sign,
    required this.signInk,
    required this.price,
    required this.priceInk,
    required this.slip,
    required this.tape,
    required this.counter,
    required this.grain,
    required this.good,
    required this.logoTint,
  });

  /// By day the menu is printed on tan card, as on the website.
  static const paper = NahumLook(
    board: NahumColors.tan,
    boardInk: NahumColors.text,
    boardFrame: Color(0x3389330A),
    boardFrameWidth: 1,
    dots: Color(0x8C7E3214),
    sign: NahumColors.rust,
    signInk: NahumColors.paper,
    price: NahumColors.field,
    priceInk: NahumColors.rustDark,
    slip: NahumColors.field,
    tape: Color(0xB3E4C58A),
    counter: Color(0xFFEBD3A6),
    grain: 0.5,
    good: NahumColors.olive,
    logoTint: null,
  );

  /// At night it is chalk on a wood-framed board, like the café's phone menu.
  static const chalk = NahumLook(
    board: Color(0xFF2B2925),
    boardInk: NahumColors.paper,
    boardFrame: Color(0xFF7A4A26),
    boardFrameWidth: 8,
    dots: Color(0x4DFFF8E7),
    sign: Color(0x00000000),
    signInk: Color(0xFFF2D58A),
    price: Color(0xFF3B3831),
    priceInk: Color(0xFFF2D58A),
    slip: Color(0xFF33251B),
    tape: Color(0x66A8794A),
    counter: Color(0xFF170F0A),
    grain: 0.12,
    good: Color(0xFFB7C27A),
    logoTint: NahumColors.nightText,
  );

  /// Pure black on white for poor light or poor eyesight.
  static const contrast = NahumLook(
    board: Color(0xFFFFFFFF),
    boardInk: Color(0xFF000000),
    boardFrame: Color(0xFF000000),
    boardFrameWidth: 2,
    dots: Color(0xFF000000),
    sign: Color(0xFF000000),
    signInk: Color(0xFFFFFFFF),
    price: Color(0xFFFFFFFF),
    priceInk: Color(0xFF000000),
    slip: Color(0xFFFFFFFF),
    tape: Color(0xFFCCCCCC),
    counter: Color(0xFFEDEDED),
    grain: 0,
    good: Color(0xFF004D00),
    logoTint: null,
  );

  final Color board;
  final Color boardInk;
  final Color boardFrame;
  final double boardFrameWidth;
  final Color dots;
  final Color sign;
  final Color signInk;
  final Color price;
  final Color priceInk;
  final Color slip;
  final Color tape;

  /// What the slip lies on.
  final Color counter;
  final double grain;

  /// Money that is right, e.g. change to give.
  final Color good;

  /// The logo's own colours vanish on a dark background.
  final Color? logoTint;

  static NahumLook of(BuildContext context) =>
      Theme.of(context).extension<NahumLook>() ?? paper;

  @override
  NahumLook copyWith() => this;

  // The two looks are different places, not two ends of a scale: switch
  // half-way instead of mixing them.
  @override
  NahumLook lerp(NahumLook? other, double t) => t < 0.5 ? this : other ?? this;
}

/// The café's logo, readable in every theme.
class NahumLogo extends StatelessWidget {
  const NahumLogo({super.key, this.height = 56});

  final double height;

  @override
  Widget build(BuildContext context) {
    final tint = NahumLook.of(context).logoTint;
    return Image.asset(
      'assets/images/nahumlogo.webp',
      package: NahumFonts.package,
      height: height,
      color: tint,
      semanticLabel: 'Café Nahum',
    );
  }
}

/// Faint paper texture over [child]'s background.
class PaperGrain extends StatelessWidget {
  const PaperGrain({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final strength = NahumLook.of(context).grain;
    if (strength == 0) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: const AssetImage(
                    'assets/images/paper-grain.png',
                    package: NahumFonts.package,
                  ),
                  repeat: ImageRepeat.repeat,
                  opacity: strength,
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// The board the menu is written on: tan card by day, chalkboard at night.
class MenuBoard extends StatelessWidget {
  const MenuBoard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = NahumLook.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: look.board,
        borderRadius: const BorderRadius.all(NahumRadius.card),
        border: Border.all(color: look.boardFrame, width: look.boardFrameWidth),
        boxShadow: NahumShadows.soft,
      ),
      child: PaperGrain(child: child),
    );
  }
}

/// A category name on a slightly crooked sign.
class BoardSign extends StatelessWidget {
  const BoardSign(this.label, {super.key, this.size = 20, this.turn = -0.018});

  final String label;
  final double size;

  /// Tilt in radians.
  final double turn;

  @override
  Widget build(BuildContext context) {
    final look = NahumLook.of(context);
    final plain = look.sign.a == 0;
    return Transform.rotate(
      angle: turn,
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: plain ? 0 : NahumSpace.md,
          vertical: plain ? 4 : 9,
        ),
        color: look.sign,
        child: Text(
          label,
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
            color: look.signInk,
            fontSize: plain ? size * 1.15 : size,
          ),
        ),
      ),
    );
  }
}

/// A dotted rule, as printed between the rows of a menu.
class DottedRule extends StatelessWidget {
  const DottedRule({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 2),
    painter: _Dots(color ?? NahumLook.of(context).dots),
  );
}

class _Dots extends CustomPainter {
  _Dots(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 1.0; x < size.width; x += 5) {
      canvas.drawCircle(Offset(x, size.height / 2), 0.8, paint);
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}

/// A paper slip held by a strip of tape, torn off along the bottom.
class PaperSlip extends StatelessWidget {
  const PaperSlip({super.key, required this.child, this.taped = true});

  final Widget child;
  final bool taped;

  static const tooth = 7.0;

  @override
  Widget build(BuildContext context) {
    final look = NahumLook.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(top: taped ? 10 : 0),
          child: CustomPaint(
            painter: _SlipShadow(),
            child: ClipPath(
              clipper: const _TornEdge(),
              child: ColoredBox(
                color: look.slip,
                child: PaperGrain(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: tooth),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (taped)
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -0.03,
                child: Container(width: 92, height: 22, color: look.tape),
              ),
            ),
          ),
      ],
    );
  }
}

Path _torn(Size size) {
  const t = PaperSlip.tooth;
  final path = Path()..lineTo(0, size.height - t);
  final teeth = (size.width / (t * 2)).round().clamp(1, 1000);
  final w = size.width / teeth;
  for (var i = 0; i < teeth; i++) {
    path
      ..lineTo(w * i + w / 2, size.height)
      ..lineTo(w * (i + 1), size.height - t);
  }
  return path
    ..lineTo(size.width, 0)
    ..close();
}

class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  @override
  Path getClip(Size size) => _torn(size);

  @override
  bool shouldReclip(_TornEdge old) => false;
}

class _SlipShadow extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    _torn(size).shift(const Offset(0, 3)),
    Paint()
      ..color = const Color(0x405B2F12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
  );

  @override
  bool shouldRepaint(_SlipShadow old) => false;
}

/// Shown where a list has nothing in it yet: what it means and what to do.
class EmptyNote extends StatelessWidget {
  const EmptyNote({
    super.key,
    required this.title,
    this.body,
    this.action,
    this.compact = false,
  });

  final String title;
  final String? body;
  final Widget? action;

  /// Only as tall as its words, instead of centred in the space.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      heightFactor: compact ? 1 : null,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(NahumSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'packages/${NahumFonts.package}/${NahumFonts.hand}',
                fontFamilyFallback: NahumFonts.fallback,
                fontSize: 22,
                color: theme.colorScheme.primary,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: NahumSpace.sm),
              Text(
                body!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: NahumSpace.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// A label with an amount at the far side. The amount shrinks rather than
/// being cut off, because a cut-off total is a wrong total.
class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.amount, {super.key, this.style, this.color});

  final String label;
  final String amount;

  /// The amount's style; the headline one by default.
  final TextStyle? style;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(label, style: text.titleLarge)),
        const SizedBox(width: NahumSpace.md),
        Flexible(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              amount,
              style: (style ?? text.headlineLarge!).copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The main button of a form, in the top bar with room around it.
class BarSave extends StatelessWidget {
  const BarSave({super.key, required this.onPressed, this.label = 'Save'});

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: NahumSpace.md),
    child: FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(72, NahumTargets.min),
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}

/// An action in the top bar: words where they fit, an icon on phones so
/// the screen's title is never pushed out.
class BarAction extends StatelessWidget {
  const BarAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.4
          ? IconButton(tooltip: label, onPressed: onPressed, icon: Icon(icon))
          : TextButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          );
}
