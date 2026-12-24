import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The screens the café uses, from a phone to a counter computer.
const sizes = {
  'phone': Size(390, 844),
  'tablet_portrait': Size(800, 1180),
  'tablet_landscape': Size(1180, 800),
  'desktop': Size(1440, 900),
};

bool _loaded = false;

/// Tests draw text as boxes unless the real fonts are loaded.
Future<void> loadRealFonts() async {
  if (_loaded) return;
  _loaded = true;
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final f in (family['fonts']! as List).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(f['asset']! as String));
    }
    await loader.load();
  }
}

/// Lets pictures (the logo, paper grain) decode: tests skip that otherwise.
Future<void> developImages(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

/// Saves what is on screen to [file].
Future<void> photograph(WidgetTester tester, File file) async {
  // Tests draw shadows as black outlines unless told otherwise.
  debugDisableShadows = false;
  RendererBinding.instance.renderViews.first.markNeedsPaint();
  tester.binding.rootElement!.visitChildren(_repaint);
  await developImages(tester);
  final view = RendererBinding.instance.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(view.paintBounds);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png!.buffer.asUint8List());
  });
  debugDisableShadows = true;
}

void _repaint(Element e) {
  e.renderObject?.markNeedsPaint();
  e.visitChildren(_repaint);
}
