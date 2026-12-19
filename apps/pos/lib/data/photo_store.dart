import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Receipt photos, kept as image files in the app's own folder on the
/// device. The database stores only each file's name.
class PhotoStore {
  PhotoStore(this.directory);

  final Directory directory;

  /// The photos folder inside the app's private support folder.
  static Future<PhotoStore> open() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'payment_photos'));
    await dir.create(recursive: true);
    return PhotoStore(dir);
  }

  File fileFor(String fileName) => File(p.join(directory.path, fileName));

  /// Writes the photo for [paymentId] and returns its file name.
  Future<String> save(String paymentId, Uint8List bytes) async {
    final name = '$paymentId-${DateTime.now().microsecondsSinceEpoch}.jpg';
    await fileFor(name).writeAsBytes(bytes, flush: true);
    return name;
  }

  Future<void> delete(String fileName) async {
    final file = fileFor(fileName);
    if (await file.exists()) await file.delete();
  }

  /// Every photo's file name, for backups.
  Future<List<String>> names() async {
    if (!await directory.exists()) return const [];
    return [
      await for (final f in directory.list())
        if (f is File) p.basename(f.path),
    ];
  }

  Future<Uint8List> read(String fileName) => fileFor(fileName).readAsBytes();

  /// Replaces every photo with [photos], when restoring a backup.
  Future<void> replaceAll(Map<String, Uint8List> photos) async {
    for (final name in await names()) {
      await delete(name);
    }
    await directory.create(recursive: true);
    for (final MapEntry(:key, :value) in photos.entries) {
      await fileFor(p.basename(key)).writeAsBytes(value, flush: true);
    }
  }
}
