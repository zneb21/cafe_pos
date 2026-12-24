import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// [bytes] as a JPEG no larger than [maxSide] on its longer side. Pictures
/// go into every backup, so they are kept small. What cannot be read as a
/// picture comes back unchanged.
Future<Uint8List> smallPicture(Uint8List bytes, int maxSide) =>
    compute(_shrink, (bytes, maxSide));

Uint8List _shrink((Uint8List, int) job) {
  final (bytes, maxSide) = job;
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    return bytes;
  }
  if (decoded == null) return bytes;
  final upright = img.bakeOrientation(decoded);
  final fits = max(upright.width, upright.height) <= maxSide;
  if (fits && bytes.length < 400 * 1024) return bytes;
  final wide = upright.width >= upright.height;
  final small = fits
      ? upright
      : img.copyResize(
          upright,
          width: wide ? maxSide : null,
          height: wide ? null : maxSide,
          interpolation: img.Interpolation.average,
        );
  return img.encodeJpg(small, quality: 78);
}
