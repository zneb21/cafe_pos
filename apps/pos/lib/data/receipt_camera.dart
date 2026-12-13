import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Takes a photo of a customer's payment receipt.
abstract interface class ReceiptCamera {
  /// True on phones and tablets, which have a camera. Desktops choose a
  /// picture file instead.
  bool get usesCamera;

  /// The photo, or null if the cashier cancelled.
  Future<Uint8List?> take();
}

class DeviceReceiptCamera implements ReceiptCamera {
  const DeviceReceiptCamera();

  @override
  bool get usesCamera => Platform.isAndroid || Platform.isIOS;

  @override
  Future<Uint8List?> take() async {
    // Large enough to read a reference number, small enough to keep
    // months of photos on a phone.
    final file = await ImagePicker().pickImage(
      source: usesCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 75,
    );
    return file?.readAsBytes();
  }
}
