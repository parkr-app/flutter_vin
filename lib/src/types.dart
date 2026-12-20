import 'dart:ui' show Color, Rect, Size;

enum VinSource { barcode, text }

class BoundingBox {
  const BoundingBox({required this.x, required this.y, required this.width, required this.height});

  factory BoundingBox.fromMap(Map<Object?, Object?> map) => BoundingBox(
        x: (map['x'] as num).toDouble(),
        y: (map['y'] as num).toDouble(),
        width: (map['width'] as num).toDouble(),
        height: (map['height'] as num).toDouble(),
      );

  final double x;
  final double y;
  final double width;
  final double height;

  Map<String, double> toMap() => {'x': x, 'y': y, 'width': width, 'height': height};

  @override
  String toString() => 'BoundingBox($x, $y, $width, $height)';
}

class FrameInfo {
  const FrameInfo({required this.frameWidth, required this.frameHeight});

  final double frameWidth;
  final double frameHeight;

  Rect toViewRect(BoundingBox box, Size view) {
    final scale = [view.width / frameWidth, view.height / frameHeight].reduce((a, b) => a > b ? a : b);
    final displayedWidth = frameWidth * scale;
    final displayedHeight = frameHeight * scale;
    final offsetX = (view.width - displayedWidth) / 2;
    final offsetY = (view.height - displayedHeight) / 2;
    return Rect.fromLTWH(
      offsetX + box.x * displayedWidth,
      offsetY + box.y * displayedHeight,
      box.width * displayedWidth,
      box.height * displayedHeight,
    );
  }
}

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

  factory VinInfo.fromMap(Map<Object?, Object?> map) => VinInfo(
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
  const VinResult({
    required this.vin,
    required this.source,
    required this.checksumValid,
    required this.info,
    this.box,
    this.frame,
  });

  factory VinResult.fromMap(Map<Object?, Object?> map) {
    final box = map['box'] as Map<Object?, Object?>?;
    final width = map['frameWidth'] as num?;
    final height = map['frameHeight'] as num?;
    return VinResult(
      vin: map['vin'] as String,
      source: VinSource.values.byName(map['source'] as String),
      checksumValid: map['checksumValid'] as bool,
      info: VinInfo.fromMap(map['info'] as Map<Object?, Object?>),
      box: box == null ? null : BoundingBox.fromMap(box),
      frame: width == null || height == null
          ? null
          : FrameInfo(frameWidth: width.toDouble(), frameHeight: height.toDouble()),
    );
  }

  final String vin;
  final VinSource source;
  final bool checksumValid;
  final VinInfo info;
  final BoundingBox? box;
  final FrameInfo? frame;

  Rect? toViewRect(Size view) {
    final box = this.box;
    final frame = this.frame;
    return box == null || frame == null ? null : frame.toViewRect(box, view);
  }

  @override
  String toString() => 'VinResult($vin, ${source.name})';
}

class VinOverlayStyle {
  const VinOverlayStyle({
    this.boxColor,
    this.boxBorderWidth,
    this.boxCornerRadius,
    this.labelBackgroundColor,
    this.labelTextColor,
    this.labelFontSize,
    this.showLabel,
  });

  final Color? boxColor;
  final double? boxBorderWidth;
  final double? boxCornerRadius;
  final Color? labelBackgroundColor;
  final Color? labelTextColor;
  final double? labelFontSize;
  final bool? showLabel;

  Map<String, Object?> toMap() => {
        'boxColor': boxColor?.toARGB32(),
        'boxBorderWidth': boxBorderWidth,
        'boxCornerRadius': boxCornerRadius,
        'labelBackgroundColor': labelBackgroundColor?.toARGB32(),
        'labelTextColor': labelTextColor?.toARGB32(),
        'labelFontSize': labelFontSize,
        'showLabel': showLabel,
      };
}

enum VinErrorCode {
  licenseRequired('ERR_LICENSE_REQUIRED'),
  camera('ERR_CAMERA'),
  file('ERR_FILE'),
  data('ERR_DATA');

  const VinErrorCode(this.value);

  final String value;

  static VinErrorCode from(String? value) =>
      VinErrorCode.values.firstWhere((code) => code.value == value, orElse: () => VinErrorCode.camera);
}

class VinException implements Exception {
  const VinException(this.code, this.message);

  final VinErrorCode code;
  final String message;

  @override
  String toString() => 'VinException(${code.value}): $message';
}

enum CameraPermission { granted, denied, undetermined }
