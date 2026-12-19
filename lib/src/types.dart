enum VinSource { barcode, text }

class VinInfo {
  const VinInfo({
    required this.vin,
    required this.wmi,
    required this.vds,
    required this.vis,
    this.region,
    this.country,
    this.make,
    this.manufacturer,
    this.vehicleType,
    required this.modelYears,
    required this.plantCode,
    required this.serialNumber,
    required this.checkDigit,
    required this.checksumValid,
    required this.checksumRequired,
  });

  factory VinInfo.fromMap(Map<dynamic, dynamic> map) => VinInfo(
        vin: map['vin'] as String,
        wmi: map['wmi'] as String,
        vds: map['vds'] as String,
        vis: map['vis'] as String,
        region: map['region'] as String?,
        country: map['country'] as String?,
        make: map['make'] as String?,
        manufacturer: map['manufacturer'] as String?,
        vehicleType: map['vehicleType'] as String?,
        modelYears: (map['modelYears'] as List).cast<int>(),
        plantCode: map['plantCode'] as String,
        serialNumber: map['serialNumber'] as String,
        checkDigit: map['checkDigit'] as String,
        checksumValid: map['checksumValid'] as bool,
        checksumRequired: map['checksumRequired'] as bool,
      );

  final String vin;
  final String wmi;
  final String vds;
  final String vis;
  final String? region;
  final String? country;
  final String? make;
  final String? manufacturer;
  final String? vehicleType;
  final List<int> modelYears;
  final String plantCode;
  final String serialNumber;
  final String checkDigit;
  final bool checksumValid;
  final bool checksumRequired;
}

class VinResult {
  const VinResult({required this.vin, required this.source, required this.checksumValid, required this.info});

  factory VinResult.fromMap(Map<dynamic, dynamic> map) => VinResult(
        vin: map['vin'] as String,
        source: VinSource.values.byName(map['source'] as String),
        checksumValid: map['checksumValid'] as bool,
        info: VinInfo.fromMap(map['info'] as Map),
      );

  final String vin;
  final VinSource source;
  final bool checksumValid;
  final VinInfo info;
}

class VinCameraError {
  const VinCameraError(this.code, this.message);

  final String code;
  final String message;
}
