import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../common/problem.dart';
import '../../common/range_bar.dart';
import '../../common/when_field.dart';
import '../../data/ids.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../customers/settle.dart';
import 'staff_providers.dart';

/// Everyone at work now.
final openShiftsProvider = FutureProvider<List<Shift>>(
  (ref) => ref.watch(databaseProvider).openShifts(),
);

final hoursRangeProvider = NotifierProvider<ReportRangeChoice, ReportRange>(
  ReportRangeChoice.new,
);

/// Shifts that began on the chosen days.
final shiftsProvider = FutureProvider<List<Shift>>((ref) {
  final r = ref.watch(hoursRangeProvider);
  final db = ref.watch(databaseProvider);
  return db.shiftsBetween(
    db.businessDay.startOf(r.from),
    db.businessDay.endOf(r.to),
  );
});

final hoursActionsProvider = Provider<HoursActions>(HoursActions.new);

class HoursActions {
  HoursActions(this._ref);

  final Ref _ref;

  DateTime get _now => _ref.read(clockProvider)();

  Future<void> clockIn(String staffId) =>
      _save(Shift(id: newId(), staffId: staffId, start: _now));

  Future<void> startBreak(Shift s) => _save(
    Shift(
      id: s.id,
      staffId: s.staffId,
      start: s.start,
      breaks: [...s.breaks, (start: _now, end: null)],
    ),
  );

  Future<void> endBreak(Shift s) => _save(
    Shift(id: s.id, staffId: s.staffId, start: s.start, breaks: _closed(s)),
  );

  Future<void> clockOut(Shift s) => _save(
    Shift(
      id: s.id,
      staffId: s.staffId,
      start: s.start,
      end: _now,
      breaks: _closed(s),
    ),
  );

  List<ShiftBreak> _closed(Shift s) => [
    for (final b in s.breaks) (start: b.start, end: b.end ?? _now),
  ];

  /// The owner's or manager's correction, written in Activity.
  Future<void> correct(Shift shift, String name, {Shift? before}) async {
    await _save(shift);
    String times(Shift s) =>
        '${formatDay(s.start)} ${formatTime(s.start)} to '
        '${s.end == null ? 'now' : formatTime(s.end!)}';
    await _log(
      before == null
          ? '$name: added ${times(shift)}'
          : '$name: ${times(before)} is now ${times(shift)}',
    );
  }

  Future<void> remove(Shift shift, String name) async {
    await _ref.read(databaseProvider).removeShift(shift.id);
    await _log(
      '$name: removed ${formatDay(shift.start)} ${formatTime(shift.start)}',
    );
    _refresh();
  }

  Future<void> _log(String what) =>
      _ref.read(auditProvider).record(AuditAction.hoursChanged, what);

  Future<void> _save(Shift s) async {
    await _ref.read(databaseProvider).saveShift(s);
    _refresh();
  }

  void _refresh() {
    _ref.invalidate(openShiftsProvider);
    _ref.invalidate(shiftsProvider);
  }
}

/// The time clock: tap a name, then clock in or out. Below it, the hours.
class HoursScreen extends ConsumerStatefulWidget {
  const HoursScreen({super.key});

  @override
  ConsumerState<HoursScreen> createState() => _HoursScreenState();
}

class _HoursScreenState extends ConsumerState<HoursScreen> {
  String? _who;

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentStaffProvider);
    final open = ref.watch(openShiftsProvider);
    final names = {
      for (final m
          in ref.watch(allStaffProvider).value ?? const <StaffMember>[])
        m.id: m.name,
    };
    final staff = ref.watch(staffListProvider).value ?? const <StaffMember>[];
    final who = staff.where((m) => m.id == _who).firstOrNull ?? me;
    final now = ref.watch(clockProvider)();
    final text = Theme.of(context).textTheme;
    final others = [
      for (final s in open.value ?? const <Shift>[])
        if (s.staffId != who?.id) s,
    ];
    final mine = (open.value ?? const <Shift>[])
        .where((s) => s.staffId == who?.id)
        .firstOrNull;
    final manages = me?.role.canManageAccounts ?? false;

    return FormPage(
      title: 'Time clock',
      maxWidth: 720,
      children: [
        if (open.hasError)
          LoadProblem(
            'Could not load the time clock.',
            error: open.error!,
            stack: open.stackTrace,
            onRetry: () => ref.invalidate(openShiftsProvider),
          )
        else if (who != null && open.hasValue) ...[
          if (staff.length > 1) ...[
            Wrap(
              spacing: NahumSpace.sm,
              runSpacing: NahumSpace.sm,
              children: [
                for (final m in staff)
                  ChoiceChip(
                    label: Text(m.name),
                    selected: m.id == who.id,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _who = m.id),
                  ),
              ],
            ),
            const SizedBox(height: NahumSpace.md),
          ],
          _MyClock(name: who.name, staffId: who.id, shift: mine, now: now),
        ],
        if (others.isNotEmpty) ...[
          const SizedBox(height: NahumSpace.lg),
          Text('Also at work', style: text.titleLarge),
          for (final s in others)
            Text(
              '${names[s.staffId] ?? 'Someone'}, since ${formatTime(s.start)}'
              '${s.onBreak ? ', on a break' : ''}'
              '${s.looksForgotten(now) ? '. Forgot to clock out?' : ''}',
              style: text.bodyLarge,
            ),
        ],
        const SizedBox(height: NahumSpace.xl),
        Text(manages ? 'Hours' : 'My hours', style: text.titleLarge),
        RangeBar(provider: hoursRangeProvider, inset: 0),
        _Hours(names: names, only: manages ? null : me?.id, now: now),
        const SizedBox(height: NahumSpace.md),
        const Hint(
          'Night hours are from 10 PM to 6 AM. Breaks of 20 minutes or less '
          'count as work.',
        ),
      ],
    );
  }
}

class _MyClock extends ConsumerWidget {
  const _MyClock({
    required this.name,
    required this.staffId,
    required this.shift,
    required this.now,
  });

  final String name;
  final String staffId;
  final Shift? shift;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final actions = ref.read(hoursActionsProvider);
    final s = shift;
    Future<void> run(Future<void> Function() action) async {
      try {
        await action();
      } catch (e, st) {
        ProblemLog.add(e, st);
        if (context.mounted) tryAgain(context, 'This was not saved');
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s == null
              ? 'Hello, $name'
              : s.onBreak
              ? '$name is on a break'
              : '$name is at work',
          style: text.headlineMedium,
        ),
        if (s != null)
          Text(
            'Since ${formatTime(s.start)}  ·  ${hoursText(s.worked(now))}',
            style: text.titleMedium,
          ),
        const SizedBox(height: NahumSpace.md),
        Wrap(
          spacing: NahumSpace.sm,
          runSpacing: NahumSpace.sm,
          children: s == null
              ? [
                  FilledButton.icon(
                    onPressed: () => run(() => actions.clockIn(staffId)),
                    icon: const Icon(Icons.login),
                    label: const Text('Clock in'),
                  ),
                ]
              : [
                  if (s.onBreak)
                    FilledButton(
                      onPressed: () => run(() => actions.endBreak(s)),
                      child: const Text('Back to work'),
                    )
                  else
                    OutlinedButton(
                      onPressed: () => run(() => actions.startBreak(s)),
                      child: const Text('Start a break'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => run(() => actions.clockOut(s)),
                    icon: const Icon(Icons.logout),
                    label: const Text('Clock out'),
                  ),
                ],
        ),
      ],
    );
  }
}

/// Each person's total, then their shifts.
class _Hours extends ConsumerWidget {
  const _Hours({required this.names, required this.only, required this.now});

  final Map<String, String> names;
  final String? only;
  final DateTime now;

  Future<void> _correct(
    BuildContext context,
    WidgetRef ref, {
    Shift? shift,
  }) async {
    final staff = ref.read(staffListProvider).value ?? const [];
    await showDialog<void>(
      context: context,
      builder: (_) => _ShiftDialog(
        shift: shift,
        staff: [
          for (final m in staff) (id: m.id, name: m.name),
          if (shift != null && !staff.any((m) => m.id == shift.staffId))
            (id: shift.staffId, name: names[shift.staffId] ?? 'Former staff'),
        ],
        now: now,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final manages = only == null;
    final byPerson = <String, List<Shift>>{};
    for (final s in ref.watch(shiftsProvider).value ?? const <Shift>[]) {
      if (only == null || s.staffId == only) {
        byPerson.putIfAbsent(s.staffId, () => []).add(s);
      }
    }
    // So a missing shift can be given to anyone.
    ref.watch(staffListProvider);
    Duration sum(List<Shift> l, Duration Function(Shift) of) =>
        l.fold(Duration.zero, (t, s) => t + of(s));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (byPerson.isEmpty) const Hint('Nobody clocked in on these days.'),
        for (final MapEntry(key: id, value: shifts) in byPerson.entries) ...[
          const SizedBox(height: NahumSpace.md),
          AmountRow(
            names[id] ?? 'Former staff',
            hoursText(sum(shifts, (s) => s.worked(now))),
            style: text.titleLarge,
          ),
          if (_extras(
                night: sum(shifts, (s) => s.night(now)),
                over: sum(shifts, (s) => s.overtime(now)),
              )
              case final extras when extras.isNotEmpty)
            Text(extras, style: text.bodyMedium),
          for (final s in shifts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${formatDay(s.start)}  ·  ${formatTime(s.start)} to '
                '${s.end == null ? 'now' : formatTime(s.end!)}',
              ),
              subtitle: s.breaks.isEmpty
                  ? null
                  : Text(
                      s.breaks.length == 1
                          ? '1 break'
                          : '${s.breaks.length} breaks',
                    ),
              trailing: Text(
                hoursText(s.worked(now)),
                style: text.titleMedium!.tabular,
              ),
              onTap: manages ? () => _correct(context, ref, shift: s) : null,
            ),
        ],
        if (manages)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _correct(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Add a missed shift'),
            ),
          ),
      ],
    );
  }

  static String _extras({required Duration night, required Duration over}) => [
    if (night > Duration.zero) '${hoursText(night)} at night',
    if (over > Duration.zero) '${hoursText(over)} past 8 hours a shift',
  ].join('  ·  ');
}

class _ShiftDialog extends ConsumerStatefulWidget {
  const _ShiftDialog({
    required this.shift,
    required this.staff,
    required this.now,
  });

  final Shift? shift;
  final List<({String id, String name})> staff;
  final DateTime now;

  @override
  ConsumerState<_ShiftDialog> createState() => _ShiftDialogState();
}

class _ShiftDialogState extends ConsumerState<_ShiftDialog> {
  late String? _who = widget.shift?.staffId ?? widget.staff.firstOrNull?.id;
  late DateTime _start =
      widget.shift?.start ?? widget.now.subtract(const Duration(hours: 8));
  late DateTime? _end = widget.shift == null ? widget.now : widget.shift!.end;

  String? get _problem {
    if (_start.isAfter(widget.now)) return 'It starts in the future.';
    final end = _end;
    if (end == null) return null;
    if (!end.isAfter(_start)) return 'It must end after it starts.';
    if (end.isAfter(widget.now)) return 'It ends in the future.';
    if (end.difference(_start) > const Duration(hours: 24)) {
      return 'That is more than a day.';
    }
    return null;
  }

  String get _name => widget.staff.firstWhere((m) => m.id == _who).name;

  Future<void> _run(Future<void> Function() action) async {
    final navigator = Navigator.of(context);
    try {
      await action();
      navigator.pop();
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) tryAgain(context, 'This was not saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final old = widget.shift;
    final actions = ref.read(hoursActionsProvider);
    final first = DateTime(widget.now.year - 1);
    return AlertDialog(
      title: Text(old == null ? 'Add a missed shift' : 'Correct the hours'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _who,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Who'),
                items: [
                  for (final m in widget.staff)
                    DropdownMenuItem(value: m.id, child: Text(m.name)),
                ],
                onChanged: old == null ? (v) => setState(() => _who = v) : null,
              ),
              const SizedBox(height: NahumSpace.md),
              WhenField(
                label: 'Started',
                value: _start,
                first: first,
                last: widget.now,
                onChanged: (d) => setState(() => _start = d),
              ),
              const SizedBox(height: NahumSpace.md),
              if (_end == null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _end = widget.now),
                    child: const Text('They have finished'),
                  ),
                )
              else
                WhenField(
                  label: 'Finished',
                  value: _end,
                  first: first,
                  last: widget.now,
                  onChanged: (d) => setState(() => _end = d),
                ),
              if (_problem != null) ...[
                const SizedBox(height: NahumSpace.sm),
                Text(
                  _problem!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (old != null)
          TextButton(
            onPressed: () => _run(() => actions.remove(old, _name)),
            child: const Text('Remove'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _problem != null || _who == null
              ? null
              : () => _run(
                  () => actions.correct(
                    Shift(
                      id: old?.id ?? newId(),
                      staffId: _who!,
                      start: _start,
                      end: _end,
                      breaks: [
                        for (final b in old?.breaks ?? const <ShiftBreak>[])
                          // A break outside the corrected times is gone.
                          if (!b.start.isBefore(_start) &&
                              (_end == null || b.start.isBefore(_end!)))
                            (
                              start: b.start,
                              end:
                                  _end != null &&
                                      (b.end == null || b.end!.isAfter(_end!))
                                  ? _end
                                  : b.end,
                            ),
                      ],
                    ),
                    _name,
                    before: old,
                  ),
                ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
