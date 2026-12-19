import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'types.dart';

const _viewType = 'app.parkr.vin/camera';

class VinCameraView extends StatefulWidget {
  const VinCameraView({
    super.key,
    this.isActive = true,
    this.torch = false,
    this.scansBarcodes = true,
    this.scansText = true,
    this.onVin,
    this.onError,
  });

  final bool isActive;
  final bool torch;
  final bool scansBarcodes;
  final bool scansText;
  final ValueChanged<VinResult>? onVin;
  final ValueChanged<VinCameraError>? onError;

  @override
  State<VinCameraView> createState() => _VinCameraViewState();
}

class _VinCameraViewState extends State<VinCameraView> {
  MethodChannel? _channel;

  Map<String, dynamic> get _props => {
        'isActive': widget.isActive,
        'torch': widget.torch,
        'scansBarcodes': widget.scansBarcodes,
        'scansText': widget.scansText,
      };

  void _created(int id) {
    _channel = MethodChannel('$_viewType/$id')..setMethodCallHandler(_handle);
  }

  Future<void> _handle(MethodCall call) async {
    final args = call.arguments as Map;
    switch (call.method) {
      case 'onVin':
        widget.onVin?.call(VinResult.fromMap(args));
      case 'onError':
        widget.onError?.call(VinCameraError(args['code'] as String, args['message'] as String));
    }
  }

  @override
  void didUpdateWidget(VinCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _channel?.invokeMethod('update', _props);
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return UiKitView(
          viewType: _viewType,
          creationParams: _props,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: _created,
        );
      case TargetPlatform.android:
        return AndroidView(
          viewType: _viewType,
          creationParams: _props,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: _created,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
