# flutter_vin

On-device VIN scanner and decoder for Flutter on iOS and Android. Reads VINs from printed text and from barcodes, checks them, and decodes the manufacturer, country and model year offline.

> Private preview. Not published to pub.dev yet.

```dart
import 'package:flutter_vin/flutter_vin.dart';

await Vin.requestCameraPermission();

VinCameraView(
  onVin: (result) => print('${result.vin} ${result.info.make} ${result.info.modelYears}'),
);

final info = await Vin.decode('WVWZZZ1KZ8W123456');
```

| API | What |
| --- | --- |
| `VinCameraView` | Camera preview. `onVin` fires once per VIN when it is confirmed. `isActive`, `torch`, `scansBarcodes`, `scansText`, `onError` |
| `Vin.scanImage(path)` | VINs in a photo |
| `Vin.decode(vin)` | Offline decoding: region, country, make, manufacturer, vehicle type, model years, plant, serial, check digit |
| `Vin.isValid(vin)` | 17 valid characters, with a valid check digit where one is required |
| `Vin.findInText(text)` | VINs in any text |

iOS needs `NSCameraUsageDescription` in `Info.plist`.

## Development

Build the core from source with `export VIN_CORE_DIR=$HOME/Documents/GitHub/vin-core/core`. On iOS add `pod 'VinKit', :path => "#{ENV['VIN_CORE_DIR']}/ios"` to the app's Podfile.
