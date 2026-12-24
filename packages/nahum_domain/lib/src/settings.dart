import 'delivery.dart';
import 'tax.dart';

/// The café's own details, set in the setup wizard and Settings.
final class CafeSettings {
  const CafeSettings({
    this.name = 'Café Nahum',
    this.address = '18 Commission Civil St, Jaro, Iloilo City',
    this.tin,
    this.vatStatus = VatStatus.vatRegistered,
    this.setupDone = false,
    this.stampsNeeded = 9,
    this.birthdayTreat = false,
    this.deliveryApps = DeliveryApp.defaults,
  });

  final String name;
  final String address;

  /// BIR tax identification number, for the receipt helper.
  final String? tin;
  final VatStatus vatStatus;

  /// False until the first-run setup is finished.
  final bool setupDone;

  /// Paid drinks before a free one. Zero turns the stamp card off.
  final int stampsNeeded;

  /// A free drink around a customer's birthday, once a year.
  final bool birthdayTreat;

  final List<DeliveryApp> deliveryApps;

  CafeSettings copyWith({
    String? name,
    String? address,
    String? Function()? tin,
    VatStatus? vatStatus,
    bool? setupDone,
    int? stampsNeeded,
    bool? birthdayTreat,
    List<DeliveryApp>? deliveryApps,
  }) => CafeSettings(
    name: name ?? this.name,
    address: address ?? this.address,
    tin: tin == null ? this.tin : tin(),
    vatStatus: vatStatus ?? this.vatStatus,
    setupDone: setupDone ?? this.setupDone,
    stampsNeeded: stampsNeeded ?? this.stampsNeeded,
    birthdayTreat: birthdayTreat ?? this.birthdayTreat,
    deliveryApps: deliveryApps ?? this.deliveryApps,
  );

  Map<String, String> toMap() => {
    'name': name,
    'address': address,
    if (tin != null) 'tin': tin!,
    'vatStatus': vatStatus.name,
    'setupDone': '$setupDone',
    'stampsNeeded': '$stampsNeeded',
    'birthdayTreat': '$birthdayTreat',
    'deliveryApps': DeliveryApp.encode(deliveryApps),
  };

  factory CafeSettings.fromMap(Map<String, String> m) {
    const d = CafeSettings();
    return CafeSettings(
      name: m['name'] ?? d.name,
      address: m['address'] ?? d.address,
      tin: m['tin'],
      vatStatus:
          m['vatStatus'] == null
              ? d.vatStatus
              : VatStatus.values.byName(m['vatStatus']!),
      setupDone: m['setupDone'] == 'true',
      stampsNeeded: int.tryParse(m['stampsNeeded'] ?? '') ?? d.stampsNeeded,
      birthdayTreat: m['birthdayTreat'] == 'true',
      deliveryApps:
          m['deliveryApps'] == null
              ? d.deliveryApps
              : DeliveryApp.decode(m['deliveryApps']!),
    );
  }
}
