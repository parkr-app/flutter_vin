import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'types.dart';

const _viewType = 'app.parkr.vin/camera';

class VinCameraView extends StatefulWidget {
  const VinCameraView({
    super.key,
    this.isActive = true,
    this.torch = false,
    this.zoom = 1,
    this.throttle = 100,
    this.showOverlay = true,
    this.overlayStyle,
    this.region,
    this.showRegion = true,
    this.showFps = false,
    this.mockImage,
    this.scansBarcodes = true,
    this.scansText = true,
    this.onVin,
    this.onError,
  });

  final bool isActive;
  final bool torch;
  final double zoom;
  final int throttle;
  final bool showOverlay;
  final VinOverlayStyle? overlayStyle;
  final BoundingBox? region;
  final bool showRegion;
  final bool showFps;
  final String? mockImage;
  final bool scansBarcodes;
  final bool scansText;
  final ValueChanged<VinResult>? onVin;
  final ValueChanged<VinException>? onError;

  @override
  State<VinCameraView> createState() => _VinCameraViewState();
}

class _VinCameraViewState extends State<VinCameraView> {
  MethodChannel? _channel;

  Map<String, Object?> get _props => {
        'isActive': widget.isActive,
        'torch': widget.torch,
        'zoom': widget.zoom,
        'throttle': widget.throttle,
        'showOverlay': widget.showOverlay,
        'overlayStyle': widget.overlayStyle?.toMap(),
        'region': widget.region?.toMap(),
        'showRegion': widget.showRegion,
        'showFps': widget.showFps,
        'mockImage': widget.mockImage,
        'scansBarcodes': widget.scansBarcodes,
        'scansText': widget.scansText,
      };

  void _onCreated(int id) {
    _channel = MethodChannel('$_viewType/$id')..setMethodCallHandler(_handle);
  }

  Future<void> _handle(MethodCall call) async {
    final args = call.arguments as Map<Object?, Object?>;
    switch (call.method) {
      case 'onVin':
        widget.onVin?.call(VinResult.fromMap(args));
      case 'onError':
        widget.onError?.call(VinException(VinErrorCode.from(args['code'] as String?), args['message'] as String? ?? ''));
    }
  }

  @override
  void didUpdateWidget(VinCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _channel?.invokeMethod<void>('update', _props);
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final params = _props;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return PlatformViewLink(
          viewType: _viewType,
          surfaceFactory: (context, controller) => AndroidViewSurface(
            controller: controller as AndroidViewController,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          ),
          onCreatePlatformView: (creation) => PlatformViewsService.initExpensiveAndroidView(
            id: creation.id,
            viewType: _viewType,
            layoutDirection: TextDirection.ltr,
            creationParams: params,
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => creation.onFocusChanged(true),
          )
            ..addOnPlatformViewCreatedListener(creation.onPlatformViewCreated)
            ..addOnPlatformViewCreatedListener(_onCreated)
            ..create(),
        );
      case TargetPlatform.iOS:
        return UiKitView(
          viewType: _viewType,
          creationParams: params,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: _onCreated,
        );
      default:
        WidgetsBinding.instance.addPostFrameCallback((_) => widget.onError?.call(
              const VinException(VinErrorCode.camera, 'flutter_vin supports iOS and Android only.'),
            ));
        return const SizedBox.expand();
    }
  }
}
