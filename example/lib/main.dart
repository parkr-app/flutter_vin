import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vin/flutter_vin.dart';

const signalYellow = Color(0xFFFFD60A);
const scanArea = BoundingBox(x: 0.05, y: 0.12, width: 0.9, height: 0.25);

void main() {
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: ScanScreen()));
}

Future<String> bundledPhotoPath() async {
  final bytes = await rootBundle.load('assets/jincheng-phone.jpg');
  final file = File('${Directory.systemTemp.path}/vin-example-jincheng.jpg');
  await file.writeAsBytes(bytes.buffer.asUint8List());
  return file.path;
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraPermission? permission;
  String? mockImage;
  bool torch = false;
  double zoom = 1;
  bool restrict = false;
  VinResult? result;
  String? error;

  @override
  void initState() {
    super.initState();
    Vin.requestCameraPermission().then((value) => setState(() => permission = value));
  }

  Future<void> _onError(VinException value) async {
    if (value.code == VinErrorCode.camera && !kReleaseMode && mockImage == null) {
      final path = await bundledPhotoPath();
      setState(() => mockImage = path);
      return;
    }
    setState(() => error = value.message);
  }

  @override
  Widget build(BuildContext context) {
    final current = permission;
    return Scaffold(
      backgroundColor: Colors.black,
      body: current == null
          ? const SizedBox.shrink()
          : current != CameraPermission.granted
              ? const Center(child: Text('Allow camera access in Settings.', style: TextStyle(color: Colors.white)))
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    VinCameraView(
                      isActive: result == null,
                      mockImage: mockImage,
                      torch: torch,
                      zoom: zoom,
                      showFps: true,
                      region: restrict ? scanArea : null,
                      overlayStyle: const VinOverlayStyle(boxColor: signalYellow),
                      onVin: (value) => setState(() => result = value),
                      onError: _onError,
                    ),
                    Positioned(
                      top: MediaQuery.paddingOf(context).top + 12,
                      right: 12,
                      child: _Controls(
                        zoom: zoom,
                        torch: torch,
                        restrict: restrict,
                        onZoom: (value) => setState(() => zoom = value),
                        onTorch: () => setState(() => torch = !torch),
                        onRestrict: () => setState(() => restrict = !restrict),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: MediaQuery.paddingOf(context).bottom + 16,
                      child: result == null
                          ? _Hint(error ?? 'Point at a VIN label or barcode')
                          : _ResultCard(result: result!, onScanAgain: () => setState(() => result = null)),
                    ),
                  ],
                ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.zoom,
    required this.torch,
    required this.restrict,
    required this.onZoom,
    required this.onTorch,
    required this.onRestrict,
  });

  final double zoom;
  final bool torch;
  final bool restrict;
  final ValueChanged<double> onZoom;
  final VoidCallback onTorch;
  final VoidCallback onRestrict;

  Widget _button({required bool selected, required VoidCallback onTap, required Widget child}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: selected ? signalYellow : const Color(0xCC1C1C1E),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(color: selected ? Colors.black : Colors.white),
                  child: DefaultTextStyle(
                    style: TextStyle(color: selected ? Colors.black : Colors.white, fontWeight: FontWeight.w600),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final level in const [1.0, 2.0, 3.0, 5.0])
            _button(selected: zoom == level, onTap: () => onZoom(level), child: Text('${level.toInt()}×')),
          _button(selected: torch, onTap: onTorch, child: const Icon(Icons.flashlight_on)),
          _button(selected: restrict, onTap: onRestrict, child: const Icon(Icons.crop_free)),
        ],
      );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 16, shadows: [Shadow(blurRadius: 4)]),
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.onScanAgain});

  final VinResult result;
  final VoidCallback onScanAgain;

  @override
  Widget build(BuildContext context) {
    final info = result.info;
    final rows = <(String, String?)>[
      ('Make', info.make),
      ('Manufacturer', info.manufacturer),
      ('Country', info.country),
      ('Region', info.region),
      ('Vehicle type', info.vehicleType),
      ('Model', info.details?.model),
      ('Trim', info.details?.trim),
      ('Body', info.details?.bodyClass),
      ('Model year', info.modelYears.isEmpty ? null : info.modelYears.join(' or ')),
      ('Check digit', '${info.checkDigit} ${info.checksumValid ? 'valid' : 'not valid'}'),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xF21C1C1E), borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              result.source == VinSource.barcode ? 'Read from barcode' : 'Read from text',
              style: const TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 6),
            Text(
              result.vin,
              style: const TextStyle(color: signalYellow, fontSize: 22, fontWeight: FontWeight.w700, fontFamily: 'Courier'),
            ),
            const SizedBox(height: 8),
            for (final (label, value) in rows)
              if (value != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(label, style: const TextStyle(color: Colors.white60)),
                      const SizedBox(width: 16),
                      Expanded(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white))),
                    ],
                  ),
                ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: signalYellow, foregroundColor: Colors.black),
              onPressed: onScanAgain,
              child: const Text('Scan again'),
            ),
          ],
        ),
      ),
    );
  }
}
