import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';
import '../audit/audit.dart';
import '../backup/backup_service.dart';
import '../staff/staff_providers.dart';

/// Whether the owner has a recovery code on this device.
final hasRecoveryCodeProvider = Provider<bool>(
  (ref) => ref.watch(protectionProvider).hasCode,
);

/// How long "Ask me next week" puts off the offer of a recovery code.
const offerCodeAgainAfter = Duration(days: 7);

const _laterKey = 'device.codeLaterAt';

/// Whether to offer a recovery code now, on a register set up before
/// there were any.
final offerCodeProvider = FutureProvider<bool>((ref) async {
  if (ref.watch(hasRecoveryCodeProvider)) return false;
  final later = await ref.watch(databaseProvider).state(_laterKey);
  final at = later == null ? null : DateTime.tryParse(later);
  return at == null ||
      ref.read(clockProvider)().difference(at).abs() >= offerCodeAgainAfter;
});

final recoveryActionsProvider = Provider<RecoveryActions>(RecoveryActions.new);

class RecoveryActions {
  RecoveryActions(this._ref);

  final Ref _ref;

  /// Makes [code] the recovery code, and locks the backups already on
  /// this device with it.
  Future<void> setCode(String code) async {
    final had = _ref.read(protectionProvider).hasCode;
    await _ref.read(protectionProvider).useCode(code);
    await _ref.read(backupServiceProvider).lockOldCopies();
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.settingsChanged,
          had ? 'Made a new recovery code' : 'Made the recovery code',
        );
    _ref.invalidate(hasRecoveryCodeProvider);
  }

  Future<void> later() async {
    await _ref
        .read(databaseProvider)
        .setState(_laterKey, _ref.read(clockProvider)().toIso8601String());
    _ref.invalidate(offerCodeProvider);
  }

  /// Whether [code] is the recovery code. A wrong one is written down.
  Future<bool> checkCode(String code) async {
    if (await _ref.read(protectionProvider).isCode(code)) return true;
    await _ref
        .read(auditProvider)
        .record(AuditAction.wrongPin, 'Wrong recovery code');
    return false;
  }

  /// Gives [owner] a new password and signs them in. False if [code] is
  /// wrong.
  Future<bool> resetPin(StaffMember owner, String code, String pin) async {
    final audit = _ref.read(auditProvider);
    if (!await checkCode(code)) return false;
    await audit.record(
      AuditAction.staffChanged,
      'Password reset with the recovery code',
    );
    await _ref.read(staffActionsProvider).update(owner, pin: pin);
    return await _ref.read(currentStaffProvider.notifier).signIn(owner, pin) ==
        null;
  }
}
