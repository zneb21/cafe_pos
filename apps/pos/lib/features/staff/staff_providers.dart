import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';

/// Everyone who can sign in, in the order they were added.
final staffListProvider = FutureProvider<List<StaffMember>>(
  (ref) => ref.watch(databaseProvider).staff(),
);

/// Everyone, including former staff, for the Staff screen.
final allStaffProvider = FutureProvider<List<StaffMember>>(
  (ref) => ref.watch(databaseProvider).staff(includeInactive: true),
);

/// Who is signed in when the app starts. Null: the lock screen shows.
/// Tests override it to start signed in.
final initialStaffProvider = Provider<StaffMember?>((ref) => null);

/// Who is using the register right now.
final currentStaffProvider = NotifierProvider<CurrentStaff, StaffMember?>(
  CurrentStaff.new,
);

class CurrentStaff extends Notifier<StaffMember?> {
  @override
  StaffMember? build() => ref.read(initialStaffProvider);

  /// Signs [member] in if [pin] is theirs.
  Future<bool> signIn(StaffMember member, String pin) async {
    final hash = await ref.read(databaseProvider).staffPin(member.id);
    if (hash == null || !member.active || !hash.matches(pin)) {
      await ref
          .read(auditProvider)
          .record(AuditAction.wrongPin, '${member.name}, signing in');
      return false;
    }
    state = member;
    return true;
  }

  void lock() => state = null;

  /// Keeps the signed-in record up to date after an edit.
  void refresh(StaffMember member) {
    if (state?.id == member.id) state = member.active ? member : null;
  }
}

final staffActionsProvider = Provider<StaffActions>(StaffActions.new);

class StaffActions {
  StaffActions(this._ref);

  final Ref _ref;

  /// Adds someone and returns them.
  Future<StaffMember> add(String name, StaffRole role, String pin) async {
    final member = StaffMember(id: newId(), name: name.trim(), role: role);
    await _ref
        .read(databaseProvider)
        .addStaff(member, PinHash.create(pin), at: _ref.read(clockProvider)());
    await _ref
        .read(auditProvider)
        .record(AuditAction.staffAdded, '${member.name}, ${role.label}');
    _refresh();
    return member;
  }

  Future<void> update(
    StaffMember member, {
    StaffRole? role,
    bool? active,
    String? pin,
  }) async {
    await _ref
        .read(databaseProvider)
        .updateStaff(
          member.id,
          role: role,
          active: active,
          pin: pin == null ? null : PinHash.create(pin),
        );
    final changes = [
      if (role != null && role != member.role) 'now ${role.label}',
      if (active == false && member.active) 'removed',
      if (active == true && !member.active) 'back on staff',
      if (pin != null) 'new PIN',
    ];
    if (changes.isNotEmpty) {
      await _ref
          .read(auditProvider)
          .record(
            AuditAction.staffChanged,
            '${member.name}: ${changes.join(', ')}',
          );
    }
    _ref
        .read(currentStaffProvider.notifier)
        .refresh(
          StaffMember(
            id: member.id,
            name: member.name,
            role: role ?? member.role,
            active: active ?? member.active,
          ),
        );
    _refresh();
  }

  void _refresh() {
    _ref.invalidate(staffListProvider);
    _ref.invalidate(allStaffProvider);
  }
}
