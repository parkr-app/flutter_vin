import 'package:flutter/services.dart';

import 'types.dart';

class Vin {
  static const _channel = MethodChannel('app.parkr.vin');

  static Future<bool> isValid(String vin) async => await _channel.invokeMethod<bool>('isValid', vin) ?? false;

  static Future<VinInfo?> decode(String vin) async {
    final map = await _channel.invokeMethod<Map>('decode', vin);
    return map == null ? null : VinInfo.fromMap(map);
  }

  static Future<List<String>> findInText(String text) async =>
      (await _channel.invokeMethod<List>('findInText', text) ?? []).cast<String>();

  static Future<List<VinResult>> scanImage(String path) async =>
      (await _channel.invokeMethod<List>('scanImage', path) ?? []).map((e) => VinResult.fromMap(e as Map)).toList();

  static Future<bool> requestCameraPermission() async =>
      await _channel.invokeMethod<bool>('requestCameraPermission') ?? false;
}
