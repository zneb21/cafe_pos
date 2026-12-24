import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// What is in the cup being drawn.
@immutable
class CupLook {
  const CupLook({
    required this.top,
    required this.bottom,
    this.hot = false,
    this.scale = 1,
    this.ice = 2,
    this.cream = false,
    this.pearls = false,
    this.shot = false,
    this.biscuit = false,
  });

  /// Colours for a drink called [name]: the poured part above, milk or
  /// syrup below.
  factory CupLook.forDrink(
    String name, {
    bool hot = false,
    double scale = 1,
    int ice = 2,
    bool cream = false,
    bool pearls = false,
    bool shot = false,
    bool biscuit = false,
  }) {
    const milk = Color(0xFFF3E3CB);
    const coffee = Color(0xFF8A5A34);
    final n = name.toLowerCase();
    bool has(List<String> words) => words.any(n.contains);
    final (top, bottom) = switch (null) {
      _ when has(['matcha']) && has(['strawberry']) => (
        const Color(0xFF8FA84B),
        const Color(0xFFE58A93),
      ),
      _ when has(['dirty', 'espresso']) && has(['matcha']) => (
        coffee,
        const Color(0xFF9DB45A),
      ),
      _ when has(['matcha']) => (const Color(0xFF8FA84B), milk),
      _ when has(['ube', 'taro']) => (const Color(0xFF8F6BB3), milk),
      _ when has(['strawberry', 'berry']) => (
        const Color(0xFFE58A93),
        const Color(0xFFD45F6E),
      ),
      _ when has(['ocean', 'blue']) => (
        const Color(0xFFBFE3E8),
        const Color(0xFF4AA3C4),
      ),
      _ when has(['lychee']) => (
        const Color(0xFFF6DDC9),
        const Color(0xFFEBB9A6),
      ),
      _ when has(['passion', 'mango', 'lemon', 'peach']) => (
        const Color(0xFFF4C04E),
        const Color(0xFFE8963A),
      ),
      _ when has(['menta', 'mint', 'tea']) => (
        const Color(0xFFD9A55A),
        const Color(0xFFB97B33),
      ),
      _ when has(['americano', 'black', 'brew']) => (
        const Color(0xFF4A2A17),
        const Color(0xFF331B0D),
      ),
      _ when has(['mocha', 'choco', 'nutella']) && !has(['white']) => (
        const Color(0xFF6B4226),
        const Color(0xFF4A2A17),
      ),
      _ when has(['biscoff', 'caramel', 'spanish', 'pumpkin', 'butter']) => (
        const Color(0xFFB07A45),
        milk,
      ),
      _ when has(['milk', 'white', 'vanilla', 'coco']) => (
        const Color(0xFFE2C49B),
        milk,
      ),
      _ => (coffee, milk),
    };
    return CupLook(
      top: top,
      bottom: bottom,
      hot: hot,
      scale: scale,
      ice: hot ? 0 : ice,
      cream: cream,
      pearls: pearls,
      shot: shot,
      biscuit: biscuit,
    );
  }

  final Color top;
  final Color bottom;

  /// A paper cup with a sleeve instead of a clear one.
  final bool hot;

  /// 1 is the biggest size.
  final double scale;

  /// 0 none, 1 less, 2 regular, 3 extra.
  final int ice;
  final bool cream;
  final bool pearls;
  final bool shot;
  final bool biscuit;

  @override
  bool operator ==(Object other) =>
      other is CupLook &&
      other.top == top &&
      other.bottom == bottom &&
      other.hot == hot &&
      other.scale == scale &&
      other.ice == ice &&
      other.cream == cream &&
      other.pearls == pearls &&
      other.shot == shot &&
      other.biscuit == biscuit;

  @override
  int get hashCode =>
      Object.hash(top, bottom, hot, scale, ice, cream, pearls, shot, biscuit);
}

/// The drink as it will be made. It fills when first shown and changes as
/// extras are chosen, so a wrong pick is seen before it is made.
class CupPicture extends StatelessWidget {
  const CupPicture(this.look, {super.key, this.size = const Size(64, 88)});

  final CupLook look;
  final Size size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration:
          MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : NahumMotion.slow,
      curve: NahumMotion.easeOut,
      builder:
          (context, fill, _) => CustomPaint(
            size: size,
            painter: _CupPainter(
              look,
              fill,
              dark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
    ),
  );
}

class _CupPainter extends CustomPainter {
  _CupPainter(this.look, this.fill, {required this.dark});

  final CupLook look;
  final double fill;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    // Every cup stands on the same counter; smaller sizes are shorter.
    final h = size.height * 0.8 * look.scale;
    final w = math.min(size.width * 0.82, size.height * 0.56) * look.scale;
    final bottom = size.height - 2;
    final top = bottom - h;
    final cx = size.width / 2;
    final inset = w * 0.13;

    double left(double y) => cx - w / 2 + inset * (y - top) / h;
    double right(double y) => cx + w / 2 - inset * (y - top) / h;
    Path slice(double from, double to) =>
        Path()
          ..moveTo(left(from), from)
          ..lineTo(right(from), from)
          ..lineTo(right(to), to)
          ..lineTo(left(to), to)
          ..close();

    final line =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..color = dark ? const Color(0xFFCDB69A) : const Color(0xFF6E4A33);

    if (look.biscuit) {
      canvas
        ..save()
        ..translate(cx + w * 0.22, top)
        ..rotate(0.25)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-w * 0.11, -h * 0.24, w * 0.22, h * 0.34),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFFB9743A),
        )
        ..restore();
    }
    if (look.cream) {
      final white = Paint()..color = const Color(0xFFFFFBF2);
      final edge =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = const Color(0x556E4A33);
      for (final (dx, dy, r) in [
        (-0.22, 0.0, 0.2),
        (0.22, 0.0, 0.2),
        (0.0, -0.05, 0.24),
        (0.0, -0.2, 0.14),
      ]) {
        final c = Offset(cx + w * dx, top + w * dy);
        canvas
          ..drawCircle(c, w * r, white)
          ..drawCircle(c, w * r, edge);
      }
    }

    canvas
      ..save()
      ..clipPath(slice(top, bottom));
    canvas.drawPath(
      slice(top, bottom),
      Paint()
        ..color = look.hot ? const Color(0xFFFFFBF2) : const Color(0x66FFFFFF),
    );
    final full = h * 0.86 * fill;
    final surface = bottom - full;
    if (look.hot) {
      // A paper cup hides the drink, so only the rim shows it.
      canvas
        ..drawPath(slice(top, top + h * 0.12 * fill), Paint()..color = look.top)
        ..drawPath(
          slice(top + h * 0.36, top + h * 0.74),
          Paint()..color = NahumColors.rust,
        );
    } else {
      canvas.drawPath(
        slice(surface, bottom),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              if (look.shot) const Color(0xFF3A1F10),
              look.top,
              look.bottom,
              look.bottom,
            ],
            stops: look.shot ? const [0, 0.3, 0.68, 1] : const [0.1, 0.6, 1],
          ).createShader(Rect.fromLTRB(cx - w, surface, cx + w, bottom)),
      );
      final cube = Paint()..color = const Color(0x8CFFFFFF);
      const spots = [
        (-0.2, 0.05, 0.3),
        (0.18, 0.09, -0.35),
        (-0.05, 0.2, 0.9),
        (0.22, 0.27, 0.2),
        (-0.24, 0.3, -0.2),
        (0.03, 0.4, 0.5),
      ];
      for (final (dx, dy, turn) in spots.take(look.ice * 2)) {
        canvas
          ..save()
          ..translate(cx + w * dx, surface + h * dy + w * 0.08)
          ..rotate(turn)
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: w * 0.21,
                height: w * 0.21,
              ),
              const Radius.circular(2.5),
            ),
            cube,
          )
          ..restore();
      }
      if (look.pearls) {
        final pearl = Paint()..color = const Color(0xFF2B160B);
        for (var i = 0; i < 9; i++) {
          canvas.drawCircle(
            Offset(
              cx + w * (-0.28 + (i % 5) * 0.14 + (i ~/ 5) * 0.07),
              bottom - w * (0.08 + (i ~/ 5) * 0.12),
            ),
            w * 0.06,
            pearl,
          );
        }
      }
    }
    canvas.restore();

    canvas
      ..drawPath(slice(top, bottom), line)
      ..drawLine(
        Offset(cx - w / 2 - 2, top),
        Offset(cx + w / 2 + 2, top),
        line..strokeWidth = 2.6,
      );
  }

  @override
  bool shouldRepaint(_CupPainter old) =>
      old.look != look || old.fill != fill || old.dark != dark;
}
