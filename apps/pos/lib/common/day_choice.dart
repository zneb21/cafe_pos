import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'format.dart';

/// A business day picked on a screen, starting at today and never later.
class DayChoice extends Notifier<DateTime> {
  @override
  DateTime build() => today();

  DateTime today() =>
      ref.read(databaseProvider).businessDay.dateOf(ref.read(clockProvider)());

  bool get isToday => state == today();

  void set(DateTime day) => state = DateTime(day.year, day.month, day.day);

  void previous() => state = DateTime(state.year, state.month, state.day - 1);

  void next() {
    if (!isToday) state = DateTime(state.year, state.month, state.day + 1);
  }
}

/// ‹ Today, Fri, Dec 11 › with a date picker in the middle.
class DayPickerBar extends ConsumerWidget {
  const DayPickerBar({super.key, required this.provider});

  final NotifierProvider<DayChoice, DateTime> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final text = Theme.of(context).textTheme;
    final isToday = day == notifier.today();

    return Row(
      children: [
        IconButton(
          tooltip: 'Day before',
          onPressed: notifier.previous,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: TextButton(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: day,
                firstDate: DateTime(2024),
                lastDate: notifier.today(),
              );
              if (picked != null) notifier.set(picked);
            },
            child: Text(
              isToday ? 'Today, ${formatDay(day)}' : formatDay(day),
              style: text.titleLarge,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next day',
          onPressed: isToday ? null : notifier.next,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
