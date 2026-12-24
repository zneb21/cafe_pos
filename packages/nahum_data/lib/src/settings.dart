part of 'database.dart';

/// Café details, the menu, QR codes and small app state.
extension SettingsRecords on PosDatabase {
  Future<String?> state(String key) async =>
      (await (select(appState)
            ..where((s) => s.key.equals(key))).getSingleOrNull())
          ?.value;

  /// Saves, or (with null) forgets, a value.
  Future<void> setState(String key, String? value) =>
      value == null
          ? (delete(appState)..where((s) => s.key.equals(key))).go()
          : into(appState).insertOnConflictUpdate(
            AppStateCompanion.insert(key: key, value: value),
          );

  Future<CafeSettings> cafeSettings() async => CafeSettings.fromMap({
    for (final r in await select(settings).get()) r.key: r.value,
  });

  Future<void> saveCafeSettings(CafeSettings s) => transaction(() async {
    await delete(settings).go();
    for (final MapEntry(:key, :value) in s.toMap().entries) {
      await into(
        settings,
      ).insert(SettingsCompanion.insert(key: key, value: value));
    }
  });

  /// The saved menu, or null before it is first saved.
  Future<String?> menuJson() async =>
      (await select(menuDocuments).getSingleOrNull())?.json;

  Future<void> saveMenuJson(String json, DateTime at) =>
      into(menuDocuments).insertOnConflictUpdate(
        MenuDocumentsCompanion.insert(
          id: const Value(1),
          json: json,
          updatedAt: at,
        ),
      );

  Future<Map<String, Uint8List>> paymentQrCodes() async => {
    for (final r in await select(paymentQrs).get()) r.methodId: r.image,
  };

  /// Saves, or (with null) removes, a method's QR picture.
  Future<void> setPaymentQr(String methodId, Uint8List? image) =>
      image == null
          ? (delete(paymentQrs)..where((q) => q.methodId.equals(methodId))).go()
          : into(paymentQrs).insertOnConflictUpdate(
            PaymentQrsCompanion.insert(methodId: methodId, image: image),
          );
}
