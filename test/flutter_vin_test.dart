import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_vin/flutter_vin.dart';

void main() {
  test('parses a VinResult map', () {
    final result = VinResult.fromMap({
      'vin': 'WVWZZZ1KZ8W123456',
      'source': 'text',
      'checksumValid': false,
      'info': {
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
      },
    });
    expect(result.source, VinSource.text);
    expect(result.info.make, 'Volkswagen');
    expect(result.info.modelYears, [2008]);
  });
}
