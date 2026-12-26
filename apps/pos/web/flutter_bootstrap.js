{{flutter_js}}
{{flutter_build_config}}

// The app keeps itself offline with sw.js, not Flutter's service worker.
_flutter.loader.load({
  // Flutter would fetch fonts from Google; tool/build_web.dart puts the
  // one it always asks for here instead.
  config: { fontFallbackBaseUrl: 'fallback_fonts/' },
});
