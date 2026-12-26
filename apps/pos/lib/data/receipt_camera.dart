import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'device/device.dart' as device;
import 'picture.dart';

/// Takes a photo of a customer's payment receipt.
abstract interface class ReceiptCamera {
  /// True on phones and tablets, which have a camera. Desktops choose a
  /// picture file instead.
  bool get usesCamera;

  /// The photo, no larger than [maxSide], or null if the cashier cancelled.
  Future<Uint8List?> take({int maxSide});
}

class DeviceReceiptCamera implements ReceiptCamera {
  const DeviceReceiptCamera();

  @override
  bool get usesCamera => device.hasCamera;

  @override
  Future<Uint8List?> take({int maxSide = 1600}) async {
    // Large enough to read a reference number, small enough to keep
    // months of photos on a phone.
    final file = await ImagePicker().pickImage(
      source: usesCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: maxSide.toDouble(),
      maxHeight: maxSide.toDouble(),
      imageQuality: 75,
    );
    if (file == null) return null;
    // Desktops hand over the file as it is, however large.
    return smallPicture(await file.readAsBytes(), maxSide);
  }
}
