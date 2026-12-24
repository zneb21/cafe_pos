import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Café Nahum brand colours, taken from the website's `universal.css`.
abstract final class NahumColors {
  static const cream = Color(0xFFF8EBD3);
  static const paper = Color(0xFFFFF8E7);
  static const sand = Color(0xFFE4C58A);
  static const tan = Color(0xFFF3DFB8);
  static const rust = Color(0xFF89330A);
  static const rustDark = Color(0xFF6B2606);
  static const orange = Color(0xFFD0680F);
  static const orangeText = Color(0xFFA04A0A);
  static const olive = Color(0xFF4F5A1E);
  static const text = Color(0xFF3B2414);
  static const footerRust = Color(0xFF973B0F);
  static const field = Color(0xFFFFFDF7);
  static const line = Color(0x3389330A);

  // Night Shift theme: warm and low-glare for 10 PM to 2 AM.
  static const nightBackground = Color(0xFF1E140E);
  static const nightSurface = Color(0xFF2A1C14);
  static const nightRaised = Color(0xFF36251A);
  static const nightText = Color(0xFFF3E4CC);
  static const nightAccent = Color(0xFFE08A3C);
}

/// Font family names bundled by this package.
abstract final class NahumFonts {
  static const display = 'Cubano';
  static const body = 'Poppins';
  static const hand = 'Gorditas';
  static const package = 'nahum_ui';

  static const peso = 'NahumPeso';

  /// For ₱ next to Cubano: one heavy weight, whatever weight is asked for.
  static const displayFallback = [
    'packages/$package/NahumPesoDisplay',
    ...fallback,
  ];

  /// Fonts tried, in order, for characters the brand fonts lack. Nahum Peso
  /// comes first so ₱ always matches Poppins; system fonts cover the rest.
  static const fallback = [
    'packages/$package/$peso',
    'Segoe UI',
    'Roboto',
    '.SF UI Text',
    'Noto Sans',
  ];
}

/// 8-point spacing scale.
abstract final class NahumSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class NahumRadius {
  static const card = Radius.circular(14);
  static const small = Radius.circular(10);
  static const pill = Radius.circular(999);
}

abstract final class NahumShadows {
  static const soft = [
    BoxShadow(color: Color(0x1F5B2F12), blurRadius: 8, offset: Offset(0, 3)),
  ];
  static const base = [
    BoxShadow(color: Color(0x265B2F12), blurRadius: 14, offset: Offset(0, 6)),
  ];
  static const lift = [
    BoxShadow(color: Color(0x335B2F12), blurRadius: 24, offset: Offset(0, 12)),
  ];
}

abstract final class NahumMotion {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
  static const easeOut = Cubic(0.2, 0, 0, 1);
  static const drawer = Cubic(0.32, 0.72, 0, 1);

  /// How far a button shrinks while pressed.
  static const pressScale = 0.96;
}

/// Minimum tap sizes: 48 for any control, 56 on register tiles.
abstract final class NahumTargets {
  static const double min = 48;
  static const double register = 56;
}
