import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_vin/flutter_vin.dart';

Map<String, Object?> _info() => {
      'vin': 'WVWZZZ1KZ8W123456',
      'wmi': 'WVW',
      'vds': 'ZZZ1KZ',
      'vis': '8W123456',
      'region': 'Europe',
      'country': 'Germany',
      'make': 'Volkswagen',
      'modelYears': [2008],
      'plantCode': 'W',
      'serialNumber': '123456',
      'checkDigit': 'Z',
      'checksumValid': false,
      'checksumRequired': false,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses a VinResult map without a box', () {
    final result = VinResult.fromMap({'vin': 'WVWZZZ1KZ8W123456', 'source': 'text', 'checksumValid': false, 'info': _info()});
    expect(result.source, VinSource.text);
    expect(result.info.make, 'Volkswagen');
    expect(result.info.modelYears, [2008]);
    expect(result.box, isNull);
    expect(result.toViewRect(const Size(100, 100)), isNull);
  });

  test('maps a camera result box to view coordinates', () {
    final result = VinResult.fromMap({
      'vin': 'WVWZZZ1KZ8W123456',
      'source': 'barcode',
      'checksumValid': false,
      'info': _info(),
      'box': {'x': 0.25, 'y': 0.5, 'width': 0.5, 'height': 0.1},
      'frameWidth': 1080,
      'frameHeight': 1920,
    });
    final rect = result.toViewRect(const Size(540, 960))!;
    expect(rect.left, closeTo(135, 0.001));
    expect(rect.top, closeTo(480, 0.001));
    expect(rect.width, closeTo(270, 0.001));
    expect(rect.height, closeTo(96, 0.001));
    final cropped = result.toViewRect(const Size(540, 1080))!;
    expect(cropped.left, closeTo(118.125, 0.001));
    expect(cropped.width, closeTo(303.75, 0.001));
  });

  test('sends overlay colours as ARGB integers', () {
    final map = const VinOverlayStyle(boxColor: Color(0xFFFFD60A), boxBorderWidth: 2).toMap();
    expect(map['boxColor'], 0xFFFFD60A);
    expect(map['boxBorderWidth'], 2);
    expect(map['labelTextColor'], isNull);
  });

  test('turns platform errors into VinException', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('app.parkr.vin'),
      (call) async => throw PlatformException(code: 'ERR_LICENSE_REQUIRED', message: 'needs a key'),
    );
    await expectLater(
      Vin.scanImage('/missing.jpg'),
      throwsA(isA<VinException>().having((e) => e.code, 'code', VinErrorCode.licenseRequired)),
    );
  });

  test('reads camera permission states', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('app.parkr.vin'),
      (call) async => call.method == 'getCameraPermission' ? 'denied' : 'granted',
    );
    expect(await Vin.getCameraPermission(), CameraPermission.denied);
    expect(await Vin.requestCameraPermission(), CameraPermission.granted);
  });
}
