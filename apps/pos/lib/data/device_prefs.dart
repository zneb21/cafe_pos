import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';

import 'problem_log.dart';
import 'providers.dart';

/// How the app looks on this device.
enum LookChoice {
  auto('Auto', 'Day by day, Night Shift from 10 PM to 5 AM'),
  day('Day', 'Always light'),
  night('Night', 'Always dark'),
  contrast('High contrast', 'Black on white, for glare or poor eyesight');

  const LookChoice(this.label, this.explained);
  final String label;
  final String explained;
}

/// One choice kept on this device. It starts at its default and changes
/// when the saved value has been read.
abstract class _DevicePref<T> extends Notifier<T> {
  String get key;
  T get initial;
  T? read(String saved);
  String write(T value);

  @override
  T build() {
    unawaited(_load());
    return initial;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(databaseProvider).state(key);
      if (saved == null || !ref.mounted) return;
      state = read(saved) ?? initial;
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
  }

  Future<void> set(T value) async {
    state = value;
    await ref.read(databaseProvider).setState(key, write(value));
  }
}

final lookChoiceProvider = NotifierProvider<LookPref, LookChoice>(LookPref.new);

class LookPref extends _DevicePref<LookChoice> {
  @override
  String get key => 'device.look';
  @override
  LookChoice get initial => LookChoice.auto;
  @override
  LookChoice? read(String saved) => LookChoice.values.asNameMap()[saved];
  @override
  String write(LookChoice value) => value.name;
}

/// Whether wide screens keep the making queue beside the menu.
final queueDockedProvider = NotifierProvider<QueueDockPref, bool>(
  QueueDockPref.new,
);

class QueueDockPref extends _DevicePref<bool> {
  @override
  String get key => 'device.queueDocked';
  @override
  bool get initial => false;
  @override
  bool? read(String saved) => saved == 'yes';
  @override
  String write(bool value) => value ? 'yes' : 'no';
}
