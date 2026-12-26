/// What differs between an installed app and the one that runs in a
/// browser: where files live, saving a file, the camera and starting again.
library;

export 'already_open.dart';
export 'device_io.dart' if (dart.library.js_interop) 'device_web.dart';
