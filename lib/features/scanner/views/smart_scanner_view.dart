// lib/features/scanner/views/smart_scanner_view.dart
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/theme/tickriq_colors.dart';
import '../../portfolio/models/position.dart';

class ScannedTickerItem {
  final String ticker;
  final String name;
  final double changePercent;
  final double price;
  bool isSelected;

  ScannedTickerItem({
    required this.ticker,
    required this.name,
    required this.changePercent,
    required this.price,
    this.isSelected = true,
  });
}

class SmartScannerView extends StatefulWidget {
  const SmartScannerView({super.key});

  @override
  State<SmartScannerView> createState() => _SmartScannerViewState();
}

class _SmartScannerViewState extends State<SmartScannerView> {
  CameraController? _cameraController;
  late final TextRecognizer _textRecognizer;
  bool _isProcessing = false;
  bool _isCameraReady = false;

  // Catalog used to enrich parsed OCR text
  final Map<String, ({String name, double change, double price})> _knownStocks = {
    'AAPL': (name: 'Apple Inc', change: 2.5, price: 238.40),
    'NVDA': (name: 'NVIDIA', change: 5.1, price: 194.79),
    'AAP': (name: 'Auto Apt', change: -3.4, price: 82.15),
    'TSLA': (name: 'Tesla Inc', change: 0.20, price: 234.65),
    'MU': (name: 'Micron technology', change: 1.20, price: 104.50),
    'TSMC': (name: 'Taiwan Semiconductor', change: -1.50, price: 168.20),
  };

  // List of discovered tickers shown in the checklist below viewfinder
  final List<ScannedTickerItem> _detectedItems = [
    ScannedTickerItem(ticker: 'AAPL', name: 'Apple Inc', changePercent: 2.5, price: 238.40, isSelected: true),
    ScannedTickerItem(ticker: 'NVDA', name: 'NVIDIA', changePercent: 5.1, price: 194.79, isSelected: true),
    ScannedTickerItem(ticker: 'AAP', name: 'Auto Apt', changePercent: -3.4, price: 82.15, isSelected: false),
  ];

  @override
  void initState() {
    super.initState();
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      final backCam = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        backCam,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() => _isCameraReady = true);
      _cameraController!.startImageStream(_processImageFrame);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  void _processImageFrame(CameraImage image) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final inputImage = _convertCameraImageToInputImage(image);
      if (inputImage == null) {
        _isProcessing = false;
        return;
      }

      final recognizedText = await _textRecognizer.processImage(inputImage);
      _matchFoundTickers(recognizedText.text);
    } catch (e) {
      debugPrint('OCR parse error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  void _matchFoundTickers(String raw) {
    final regex = RegExp(r'\b[A-Z]{1,5}\b');
    final matches = regex.allMatches(raw).map((m) => m.group(0)!).toSet();

    for (final sym in matches) {
      if (_knownStocks.containsKey(sym) && !_detectedItems.any((item) => item.ticker == sym)) {
        final meta = _knownStocks[sym]!;
        setState(() {
          _detectedItems.insert(
            0,
            ScannedTickerItem(
              ticker: sym,
              name: meta.name,
              changePercent: meta.change,
              price: meta.price,
              isSelected: true,
            ),
          );
        });
      }
    }
  }

  InputImage? _convertCameraImageToInputImage(CameraImage image) {
    if (_cameraController == null) return null;
    final camera = _cameraController!.description;
    final sensorOrientation = camera.sensorOrientation;

    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation = _orientations[_cameraController!.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  static final Map<DeviceOrientation, int> _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  @override
  void dispose() {
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _detectedItems.where((i) => i.isSelected).length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          children: [
            // Top Search Bar with Scanner Icon
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                readOnly: true,
                onTap: () => context.pop(),
                decoration: const InputDecoration(
                  hintText: 'Search stocks or ticker',
                  hintStyle: TextStyle(color: Colors.black45, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.black87),
                  suffixIcon: Icon(Icons.crop_free, color: Colors.black87),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Live Viewfinder matching Screen - Camera Scanner
            Container(
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2623),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Camera feed background (or fallback preview if on simulator)
                  if (_isCameraReady && _cameraController != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox.expand(child: CameraPreview(_cameraController!)),
                    ),
                  // Green viewfinder bounding frame
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: TickrColors.neonGreen, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'AAPL 238.40  -1.5%    NVDA 194.79  +10.2%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Center ticker instructions
            const Center(
              child: Text(
                'Center the ticker in the frame',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 16),

            // Results Section Card: Stocks & ETFs / Found count
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: const BoxDecoration(
                color: Color(0xFFB9F6CA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Stocks & ETFs',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Found $selectedCount',
                    style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // Detected Checklist Items
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE5E7EB)),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Column(
                children: _detectedItems.map((item) {
                  final isPositive = item.changePercent >= 0;
                  return Container(
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                    child: Row(
                      children: [
                        // Green Ticker Badge
                        Container(
                          width: 48,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF98E8C9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.ticker,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Stock Name
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                          ),
                        ),
                        // Percent Change
                        Text(
                          '${isPositive ? '+' : ''}${item.changePercent.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isPositive ? TickrColors.neonGreen : TickrColors.brightRed,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Checkbox
                        Checkbox(
                          value: item.isSelected,
                          activeColor: Colors.black87,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                          onChanged: (val) {
                            setState(() => item.isSelected = val ?? false);
                          },
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Action Buttons: Confirm & Cancel
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    final selected = _detectedItems.where((i) => i.isSelected).toList();
                    if (selected.isNotEmpty) {
                      final first = selected.first;
                      final pos = Position(
                        ticker: first.ticker,
                        companyName: first.name,
                        shares: 120,
                        currentPrice: first.price,
                        totalReturn: 3344.00,
                        dailyChangePercent: first.changePercent,
                        acquisitionDate: DateTime(2025, 11, 3),
                      );
                      context.push('/portfolio/ticker/${first.ticker}', extra: pos);
                    } else {
                      context.pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}