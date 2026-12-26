/// Opening the café's records, copying them and reading a copy: with
/// SQLite in a file, or in a browser.
library;

export 'open_store.dart' if (dart.library.js_interop) 'open_store_web.dart';
export 'protection.dart' show StoreLocked;
