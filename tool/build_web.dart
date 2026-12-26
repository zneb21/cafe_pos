// Builds the web app into apps/pos/build/web, ready to publish and able to
// open without internet. Run from the repository root:
//   dart tool/build_web.dart [/path/it/is/served/from/]
import 'dart:convert';
import 'dart:io';

/// Large files only some browsers use. They are kept once they are used.
final _kindOfBrowser = RegExp(
  r'^canvaskit/(chromium|experimental|skwasm|wimp)|\.symbols$',
);

Future<void> main(List<String> args) async {
  final base = args.isEmpty ? '/cafe_pos/' : args.single;
  final flutter = await Process.start(
    'flutter',
    [
      'build',
      'web',
      '--release',
      // CanvasKit comes with the app, not from Google.
      '--no-web-resources-cdn',
      '--no-wasm-dry-run',
      '--base-href=$base',
    ],
    workingDirectory: 'apps/pos',
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await flutter.exitCode != 0) exit(1);

  final out = Directory('apps/pos/build/web');
  final unused = File('${out.path}/flutter_service_worker.js');
  if (unused.existsSync()) unused.deleteSync();

  // The app's own font where Flutter looks for Roboto. See
  // web/flutter_bootstrap.js.
  final script = File('${out.path}/main.dart.js').readAsStringSync();
  final roboto = RegExp(r'roboto/v\d+/[\w-]+\.woff2').firstMatch(script);
  if (roboto == null) {
    stderr.writeln('Flutter asks for Roboto in a new way; check the network.');
    exit(1);
  }
  final fallback = File('${out.path}/fallback_fonts/${roboto[0]}');
  fallback.parent.createSync(recursive: true);
  File('packages/nahum_ui/fonts/Poppins-Regular.ttf').copySync(fallback.path);

  final files = <String>[];
  var version = 0xcbf29ce484222325;
  final all = out.listSync(recursive: true).whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in all) {
    final name = file.path.substring(out.path.length + 1).replaceAll(r'\', '/');
    if (name == 'sw.js' || name.startsWith('.')) continue;
    for (final b in utf8.encode(name).followedBy(file.readAsBytesSync())) {
      version = (version ^ b) * 0x100000001b3;
    }
    if (!_kindOfBrowser.hasMatch(name)) files.add(name);
  }
  final id = (version & 0x7fffffffffffffff).toRadixString(16);
  final worker = File('tool/web_offline.js')
      .readAsStringSync()
      .replaceFirst("'VERSION'", jsonEncode(id))
      .replaceFirst("['FILES']", jsonEncode(files));
  File('${out.path}/sw.js').writeAsStringSync(worker);
  // GitHub Pages would leave out files that start with an underscore.
  File('${out.path}/.nojekyll').writeAsStringSync('');
  stdout.writeln('Offline copy $id: ${files.length} files');
}
