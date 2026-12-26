import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/device/device.dart';
import '../register/cart.dart';

final newVersionProvider = Provider<ValueListenable<bool>>(
  (_) => newVersionReady,
);
final useNewVersionProvider = Provider<Future<void> Function()>(
  (_) => useNewVersion,
);

/// Says above [child] that a new version is ready. It waits while there is
/// an order on the slip, so nothing moves under a finger in the middle of
/// a sale.
class NewVersionNote extends ConsumerStatefulWidget {
  const NewVersionNote({
    super.key,
    required this.mayLeave,
    required this.child,
  });

  /// Asks about typing that would be lost.
  final Future<bool> Function() mayLeave;
  final Widget child;

  @override
  ConsumerState<NewVersionNote> createState() => _NewVersionNoteState();
}

class _NewVersionNoteState extends ConsumerState<NewVersionNote> {
  bool _later = false;
  bool _updating = false;

  Future<void> _update() async {
    if (!await widget.mayLeave() || !mounted) return;
    setState(() => _updating = true);
    try {
      await ref.read(useNewVersionProvider)();
    } catch (_) {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: ref.watch(newVersionProvider),
    builder: (context, ready, _) {
      final show = ready && !_later && ref.watch(cartProvider).isEmpty;
      final scheme = Theme.of(context).colorScheme;
      return Column(
        children: [
          if (show)
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Material(
                color: scheme.secondaryContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(left: NahumSpace.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              _updating
                                  ? 'Updating…'
                                  : 'A new version is ready.',
                              style: Theme.of(context).textTheme.titleSmall!
                                  .copyWith(color: scheme.onSecondaryContainer),
                            ),
                          ),
                        ),
                        if (!_updating) ...[
                          TextButton(
                            onPressed: () => setState(() => _later = true),
                            child: const Text('Later'),
                          ),
                          TextButton(
                            onPressed: _update,
                            child: const Text('Update now'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: show,
              child: widget.child,
            ),
          ),
        ],
      );
    },
  );
}
