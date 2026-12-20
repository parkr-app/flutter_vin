import 'package:flutter/services.dart';

import 'types.dart';

const _channel = MethodChannel('app.parkr.vin');

Future<T?> _invoke<T>(String method, [Object? arguments]) async {
  try {
    return await _channel.invokeMethod<T>(method, arguments);
  } on PlatformException catch (error) {
    throw VinException(VinErrorCode.from(error.code), error.message ?? error.code);
  }
}

abstract final class Vin {
  static Future<bool> isValid(String vin) async => await _invoke<bool>('isValid', vin) ?? false;

  static Future<VinInfo?> decode(String vin) async {
    final map = await _invoke<Map<Object?, Object?>>('decode', vin);
    return map == null ? null : VinInfo.fromMap(map);
  }

  static Future<List<String>> findInText(String text) async =>
      (await _invoke<List<Object?>>('findInText', text) ?? const []).cast<String>();

  static Future<List<VinResult>> scanImage(String path) async => [
        for (final result in await _invoke<List<Object?>>('scanImage', path) ?? const [])
          VinResult.fromMap(result as Map<Object?, Object?>),
      ];

  static Future<void> setTelemetryEnabled(bool enabled) => _invoke<void>('setTelemetryEnabled', enabled);

  static Future<CameraPermission> getCameraPermission() async =>
      _permission(await _invoke<String>('getCameraPermission'));

  static Future<CameraPermission> requestCameraPermission() async =>
      _permission(await _invoke<String>('requestCameraPermission'));

  static CameraPermission _permission(String? value) =>
      CameraPermission.values.firstWhere((p) => p.name == value, orElse: () => CameraPermission.undetermined);
}
