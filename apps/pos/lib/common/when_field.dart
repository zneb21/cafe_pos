import 'package:flutter/material.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'format.dart';

/// A day, and a time if [withTime], picked by tapping.
class WhenField extends StatelessWidget {
  const WhenField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.withTime = true,
    this.empty = 'Not set',
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime first;
  final DateTime last;
  final bool withTime;
  final String empty;

  DateTime get _start {
    final v = value ?? DateTime.now();
    if (v.isBefore(first)) return first;
    return v.isAfter(last) ? last : v;
  }

  Future<void> _pickDay(BuildContext context) async {
    final day = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: first,
      lastDate: last,
    );
    if (day == null) return;
    final v = value;
    onChanged(
      withTime && v != null
          ? DateTime(day.year, day.month, day.day, v.hour, v.minute)
          : day,
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final v = value ?? _start;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(v),
    );
    if (time == null) return;
    onChanged(DateTime(v.year, v.month, v.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final v = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: NahumSpace.xs),
        Wrap(
          spacing: NahumSpace.sm,
          runSpacing: NahumSpace.sm,
          children: [
            OutlinedButton.icon(
              onPressed: () => _pickDay(context),
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(v == null ? empty : formatDay(v)),
            ),
            if (withTime && v != null)
              OutlinedButton.icon(
                onPressed: () => _pickTime(context),
                icon: const Icon(Icons.schedule, size: 18),
                label: Text(formatTime(v)),
              ),
          ],
        ),
      ],
    );
  }
}
