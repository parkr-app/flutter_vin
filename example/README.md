# flutter_vin example

Live VIN scanning with zoom, torch, a restricted scan area and the decoded result. Simulators and emulators have no camera, so debug builds scan `assets/jincheng-phone.jpg` instead: a photo by Michiel1972 at Dutch Wikipedia ([Framenummer voorbeeld.jpg](https://commons.wikimedia.org/wiki/File:Framenummer_voorbeeld.jpg)), CC BY-SA 3.0, placed on a blurred copy of itself.

```sh
../scripts/fetch-binaries.sh
flutter run
```

To build the Android core from source, set `VIN_CORE_DIR` to a `vin-core/core` checkout.
