import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'browser_store.dart';

/// Lets the app keep files in a browser with the same code that keeps them
/// on a phone or computer: `File` and `Directory` lead here instead of to a
/// disk. Only what the app uses is supported; the rest throws.
final class BrowserFiles extends IOOverrides {
  BrowserFiles._(this._store, this._sizes, this._open);

  static const appFolder = '/cafe-nahum';
  static const _temp = '/temp';

  final BrowserStore _store;

  /// Every kept path and its size. Folders end in a slash.
  final Map<String, int> _sizes;

  /// Files kept in memory: temporary ones, and logs, which are written
  /// without waiting.
  final Map<String, Uint8List> _open;

  static Future<BrowserFiles> open(BrowserStore store) async {
    final sizes = await store.fileSizes();
    return BrowserFiles._(store, sizes, {
      for (final path in sizes.keys)
        if (path.endsWith('.log')) path: ?await store.readFile(path),
    });
  }

  @override
  File createFile(String path) => _File(this, path);

  @override
  Directory createDirectory(String path) => _Directory(this, path);

  @override
  Directory getSystemTempDirectory() => _Directory(this, _temp);

  static bool _isTemp(String path) => path.startsWith('$_temp/');

  Future<void> _write(String path, Uint8List bytes) async {
    if (_isTemp(path) || path.endsWith('.log')) _open[path] = bytes;
    if (!_isTemp(path)) await _store.writeFile(path, bytes);
    _sizes[path] = bytes.length;
  }

  Future<void> _delete(List<String> paths) async {
    await _store.deleteFiles(paths.where((f) => !_isTemp(f)));
    for (final path in paths) {
      _sizes.remove(path);
      _open.remove(path);
    }
  }

  Future<void> _move(Map<String, String> paths) async {
    if (paths.entries.any((e) => _isTemp(e.key) || _isTemp(e.value))) {
      throw UnsupportedError('Temporary files are not moved');
    }
    await _store.moveFiles(paths);
    for (final MapEntry(key: from, value: to) in paths.entries) {
      _sizes[to] = _sizes.remove(from)!;
      if (_open.remove(from) case final bytes?) _open[to] = bytes;
    }
  }

  Iterable<String> _inside(String folder) =>
      _sizes.keys.where((f) => f.startsWith('$folder/'));
}

class _File implements File {
  _File(this._files, this.path);

  final BrowserFiles _files;

  @override
  final String path;

  int get _size =>
      _files._sizes[path] ??
      (throw PathNotFoundException(path, const OSError('No such file')));

  @override
  bool existsSync() => _files._sizes.containsKey(path);

  @override
  Future<bool> exists() async => existsSync();

  @override
  int lengthSync() => _size;

  @override
  Future<int> length() async => _size;

  @override
  Future<Uint8List> readAsBytes() async {
    _size;
    return _files._open[path] ??
        await _files._store.readFile(path) ??
        (throw FileSystemException('The browser lost a file', path));
  }

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      encoding.decode(await readAsBytes());

  @override
  String readAsStringSync({Encoding encoding = utf8}) {
    _size;
    return encoding.decode(_files._open[path]!);
  }

  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    if (mode != FileMode.write) throw UnsupportedError('$mode');
    await _files._write(path, Uint8List.fromList(bytes));
    return this;
  }

  /// Only for logs: readable at once, saved a moment later.
  @override
  void writeAsStringSync(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) {
    final before = mode == FileMode.append ? _files._open[path] : null;
    final bytes = Uint8List.fromList([
      ...?before,
      ...encoding.encode(contents),
    ]);
    _files._sizes[path] = bytes.length;
    unawaited(_files._write(path, bytes).catchError((_) {}));
  }

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async {
    _size;
    await _files._delete([path]);
    return this;
  }

  @override
  Future<File> rename(String newPath) async {
    _size;
    await _files._move({path: newPath});
    return _File(_files, newPath);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('File.${invocation.memberName} in a browser');
}

class _Directory implements Directory {
  _Directory(this._files, String path) : path = p.normalize(path);

  final BrowserFiles _files;

  @override
  final String path;

  @override
  bool existsSync() => _files._inside(path).isNotEmpty;

  @override
  Future<bool> exists() async => existsSync();

  @override
  Future<Directory> create({bool recursive = false}) async {
    if (!existsSync()) await _files._write('$path/', Uint8List(0));
    return this;
  }

  @override
  Future<Directory> createTemp([String? prefix]) => _Directory(
    _files,
    '$path/${prefix ?? ''}${DateTime.now().microsecondsSinceEpoch}',
  ).create();

  @override
  Stream<FileSystemEntity> list({
    bool recursive = false,
    bool followLinks = true,
  }) => Stream.fromIterable([
    for (final f in _files._inside(path))
      if (!f.endsWith('/') && p.dirname(f) == path) _File(_files, f),
  ]);

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async {
    await _files._delete(_files._inside(path).toList());
    return this;
  }

  @override
  Future<Directory> rename(String newPath) async {
    await _files._move({
      for (final f in _files._inside(path).toList())
        f: '$newPath${f.substring(path.length)}',
    });
    return _Directory(_files, newPath);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Directory.${invocation.memberName} in a browser');
}
