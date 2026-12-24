import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

/// A kept picture's bytes. Every change gets a new file name.
final pictureProvider = FutureProvider.autoDispose.family<Uint8List, String>(
  (ref, name) => ref.watch(photoStoreProvider).read(name),
);

/// An item's picture, square, or nothing if it cannot be read.
class MenuPhoto extends ConsumerWidget {
  const MenuPhoto(this.fileName, {super.key, this.size = 72});

  final String fileName;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(pictureProvider(fileName)).value;
    if (bytes == null) return SizedBox.square(dimension: size);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
      ),
    );
  }
}
