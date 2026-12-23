# flutter_vin

On-device VIN scanner and decoder for Flutter on iOS and Android. Reads VINs from printed text and from barcodes, checks them, and decodes the manufacturer, country and model year offline.

> Private preview. Not published to pub.dev yet.

```dart
import 'package:flutter_vin/flutter_vin.dart';

final permission = await Vin.requestCameraPermission();

VinCameraView(
  isActive: permission == CameraPermission.granted,
  zoom: 2,
  onVin: (result) => print('${result.vin} ${result.info.make} ${result.info.modelYears}'),
);

final info = await Vin.decode('WVWZZZ1KZ8W123456');
```

| API | What |
| --- | --- |
| `VinCameraView` | Camera preview. `onVin` fires once per VIN when it is confirmed. `isActive`, `torch`, `zoom`, `throttle` (minimum milliseconds between `onVin` calls, 100 by default; scanning and boxes are not slowed), `showOverlay`, `overlayStyle` (`VinOverlayStyle`: box and label colours, widths, font size), `region` (scan only inside a `BoundingBox`, fractions of the view) and `showRegion` (dim outside it), `showFps`, `mockImage` (a file path to scan instead of the camera, for simulators), `scansBarcodes`, `scansText`, `onError` |
| `Vin.scanImage(path)` | VINs in a photo (PRO) |
| `Vin.decode(vin)` | Offline decoding: region, country, make, manufacturer, vehicle type, model years, plant, serial, check digit |
| `Vin.isValid(vin)` | 17 valid characters, with a valid check digit where one is required |
| `Vin.findInText(text)` | VINs in any text |
| `Vin.getCameraPermission()`, `Vin.requestCameraPermission()` | `CameraPermission.granted`, `denied` or `undetermined` |
| `Vin.setTelemetryEnabled(enabled)` | Turns runtime telemetry on or off |

Camera results carry `box` (where the VIN was, as fractions of the upright frame) and `frame`; `result.toViewRect(size)` maps the box to a view of that size, for drawing your own overlay. Errors are `VinException`s with a `VinErrorCode`: `camera`, `file`, `data` or `licenseRequired`.

iOS needs `NSCameraUsageDescription` in `Info.plist`.

## Offline vehicle database (PRO)

Without it, decoding gives the make, country, model year and plant code. The optional database, about 1.9 MB, adds a `details` object with the model, series, trim, body, engine, fuel, transmission, drive and factory. It is read by the native SDK and never goes online. It covers vehicles sold in the US, of every type; for other vehicles `details` is missing. PRO feature: it needs a license key in release builds.

Turn it on in your app's `pubspec.yaml`:

```yaml
flutter:
  assets:
    - packages/flutter_vin/db/vin-db.bin
```

```dart
final info = await Vin.decode('1HGCM82633A004352');
print(info?.details?.model);
```

## Licensing

| | Development builds | Release builds without a key | Release builds with a key |
| --- | --- | --- | --- |
| Live scanning, VIN results, offline decoding, default overlay | ✓ | ✓ | ✓ |
| PRO features: offline vehicle database, photos, zoom, torch, overlay style, scan area, hiding the overlay or dimming, custom throttle | ✓ | Off | ✓ |

Development builds are debug, iOS simulator, TestFlight and ad-hoc builds. On Android only debuggable builds count, so a release build needs a key on an emulator too. Without a key, release builds fall back quietly and never crash: default settings are used, torch and zoom stay off, the camera shows "VIN: functionality is limited", and `Vin.scanImage` throws `VinException` with `VinErrorCode.licenseRequired`.

Get a key at [vin.parkr.app](https://vin.parkr.app). A key is bound to your app ids and works on every platform and framework. Add it as `VinLicenseKey` (String) in `ios/Runner/Info.plist`, and in `android/app/src/main/AndroidManifest.xml` inside `<application>`:

```xml
<meta-data android:name="app.parkr.vin.LICENSE_KEY" android:value="eyJ2Ijox..." />
```

The plugin code in this repository is MIT licensed. The bundled VinKit native SDK is licensed under the [Parkr VIN SDK License Agreement](SDK-LICENSE.md).

## Telemetry

The SDK sends at most one small anonymous report a day per device to `vin.parkr.app`: app id and version, platform, OS and SDK versions, build type, license state and the names of disabled PRO features. It never contains device or user identifiers, images or VINs. Turn it off with `setTelemetryEnabled(false)`, `VinTelemetryEnabled` (Boolean) in `Info.plist` or the `app.parkr.vin.TELEMETRY_ENABLED` manifest entry.

## Example

[`example/`](example) scans live with zoom, torch and a restricted scan area, and shows the decoded VIN. Simulators and emulators scan a bundled photo instead of the camera.

## Development

`scripts/fetch-binaries.sh` downloads `VinKit.xcframework` for the version in `pubspec.yaml` into `ios/flutter_vin/Frameworks`; before the first release, copy it from a `vin-core` build (`core/dist/ios`) instead. To build the Android core from source, set `VIN_CORE_DIR` to a `vin-core/core` checkout.
