part of 'database.dart';

/// Who works here.
extension StaffRecords on PosDatabase {
  Future<void> addStaff(StaffMember member, PinHash pin, {DateTime? at}) =>
      into(staffMembers).insert(
        StaffMembersCompanion.insert(
          id: member.id,
          name: member.name.trim(),
          role: member.role.name,
          pinSalt: pin.salt,
          pinHash: pin.hash,
          active: Value(member.active),
          createdAt: at ?? DateTime.now(),
        ),
      );

  /// Staff in the order they were added; only those who can sign in
  /// unless [includeInactive].
  Future<List<StaffMember>> staff({bool includeInactive = false}) async {
    final q = select(staffMembers)
      ..orderBy([(s) => OrderingTerm(expression: s.createdAt)]);
    if (!includeInactive) q.where((s) => s.active.equals(true));
    return [
      for (final r in await q.get())
        StaffMember(
          id: r.id,
          name: r.name,
          role: StaffRole.values.byName(r.role),
          active: r.active,
        ),
    ];
  }

  Future<PinHash?> staffPin(String staffId) async {
    final r =
        await (select(staffMembers)
          ..where((s) => s.id.equals(staffId))).getSingleOrNull();
    return r == null ? null : PinHash(salt: r.pinSalt, hash: r.pinHash);
  }

  Future<void> updateStaff(
    String staffId, {
    String? name,
    StaffRole? role,
    bool? active,
    PinHash? pin,
  }) => (update(staffMembers)..where((s) => s.id.equals(staffId))).write(
    StaffMembersCompanion(
      name: name == null ? const Value.absent() : Value(name.trim()),
      role: role == null ? const Value.absent() : Value(role.name),
      active: active == null ? const Value.absent() : Value(active),
      pinSalt: pin == null ? const Value.absent() : Value(pin.salt),
      pinHash: pin == null ? const Value.absent() : Value(pin.hash),
    ),
  );
}
