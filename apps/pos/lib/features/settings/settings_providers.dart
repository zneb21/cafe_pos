import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';
import '../audit/audit.dart';

/// The café's details and VAT status.
final cafeSettingsProvider = FutureProvider<CafeSettings>(
  (ref) => ref.watch(databaseProvider).cafeSettings(),
);

/// Payment method id → its QR code picture, shown when a customer pays.
final paymentQrsProvider = FutureProvider<Map<String, Uint8List>>(
  (ref) => ref.watch(databaseProvider).paymentQrCodes(),
);

final settingsActionsProvider = Provider<SettingsActions>(SettingsActions.new);

class SettingsActions {
  SettingsActions(this._ref);

  final Ref _ref;

  Future<void> save(CafeSettings next, {bool log = true}) async {
    final db = _ref.read(databaseProvider);
    final before = await db.cafeSettings();
    await db.saveCafeSettings(next);
    _ref.invalidate(cafeSettingsProvider);
    if (!log) return;
    final changes = [
      if (before.name != next.name) 'name',
      if (before.address != next.address) 'address',
      if (before.tin != next.tin) 'TIN',
      if (before.vatStatus != next.vatStatus)
        next.vatStatus == VatStatus.vatRegistered
            ? 'now VAT-registered'
            : 'now non-VAT',
      if (before.stampsNeeded != next.stampsNeeded)
        next.stampsNeeded == 0
            ? 'stamp card off'
            : '${next.stampsNeeded} stamps for a free drink',
      if (before.birthdayTreat != next.birthdayTreat)
        'birthday treat ${next.birthdayTreat ? 'on' : 'off'}',
      if (DeliveryApp.encode(before.deliveryApps) !=
          DeliveryApp.encode(next.deliveryApps))
        'delivery apps',
    ];
    if (changes.isNotEmpty) {
      await _ref
          .read(auditProvider)
          .record(AuditAction.settingsChanged, 'Café ${changes.join(', ')}');
    }
  }

  Future<void> setQr(String methodId, Uint8List? image) async {
    await _ref.read(databaseProvider).setPaymentQr(methodId, image);
    _ref.invalidate(paymentQrsProvider);
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.settingsChanged,
          '${image == null ? 'Removed' : 'Changed'} the $methodId QR code',
        );
  }
}
