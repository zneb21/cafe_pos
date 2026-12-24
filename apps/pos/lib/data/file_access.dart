import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Saving files the owner chooses where to keep (a folder, SD card, USB
/// drive) and opening one back. Nothing is sent anywhere.
abstract class FileAccess {
  /// Asks where to save and writes [bytes]. False if cancelled.
  Future<bool> save(String fileName, Uint8List bytes, {String? mimeType});

  /// Lets the owner pick a file; null if cancelled.
  Future<({String name, Uint8List bytes})?> open({List<String>? extensions});

  /// Whether this device lets the app keep writing to a chosen folder.
  bool get canPickFolder;

  Future<String?> pickFolder();
}

class DeviceFileAccess implements FileAccess {
  const DeviceFileAccess();

  @override
  bool get canPickFolder => Platform.isWindows || Platform.isLinux;

  @override
  Future<String?> pickFolder() async => (await FilePicker.pickDirectory(
    dialogTitle: 'Choose a folder',
  ))?.toFilePath();

  @override
  Future<bool> save(
    String fileName,
    Uint8List bytes, {
    String? mimeType,
  }) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType ?? 'application/octet-stream',
      dialogTitle: 'Save $fileName',
    );
    return uri != null;
  }

  @override
  Future<({String name, Uint8List bytes})?> open({
    List<String>? extensions,
  }) async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Choose a file',
      type: extensions == null ? FileType.any : FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) return null;
    return (name: file.name, bytes: await file.xFile.readAsBytes());
  }
}

final fileAccessProvider = Provider<FileAccess>(
  (ref) => const DeviceFileAccess(),
);
