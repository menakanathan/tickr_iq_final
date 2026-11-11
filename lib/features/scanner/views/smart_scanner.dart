import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../portfolio/bloc/portfolio_bloc.dart';
import '../../portfolio/models/holding.dart';

class SmartScannerView extends StatefulWidget {
  const SmartScannerView({super.key});

  @override
  State<SmartScannerView> createState() => _SmartScannerViewState();
}

class _SmartScannerViewState extends State<SmartScannerView> with WidgetsBindingObserver {
  CameraController? _cameraController;
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  bool _isProcessingFrame = false;
  bool _isCameraInitialized = false;
  String? _lastScannedSymbol;

  // Regex targeting 1 to 5 uppercase alphanumeric stock ticker symbols
  final RegExp _tickerPattern = RegExp(r'\b[A-Z]{1,5}\b');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      final backCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      _cameraController = controller;
      await controller.initialize();

      if (!mounted) return;

      await controller.startImageStream(_processCameraImage);
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessingFrame || !mounted) return;
    _isProcessingFrame = true;

    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation90deg,
          format: InputImageFormat.yuv420,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      for (final TextBlock block in recognizedText.blocks) {
        for (final TextLine line in block.lines) {
          final match = _tickerPattern.firstMatch(line.text);
          if (match != null) {
            final detectedSymbol = match.group(0)!;
            if (detectedSymbol != _lastScannedSymbol) {
              _lastScannedSymbol = detectedSymbol;
              _handleTickerMatch(detectedSymbol);
              break;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Frame OCR processing error: $e');
    } finally {
      _isProcessingFrame = false;
    }
  }

  void _handleTickerMatch(String scannedSymbol) {
    if (!mounted) return;

    final portfolioState = context.read<PortfolioBloc>().state;
    final Holding? matchedHolding = portfolioState.holdings.cast<Holding?>().firstWhere(
      (h) => h?.ticker.toUpperCase() == scannedSymbol.toUpperCase(),
      orElse: () => null,
    );

    final bool isOwned = matchedHolding != null;

    _showTickerBottomSheet(
      scannedTicker: scannedSymbol,
      matchedHolding: matchedHolding,
      isOwned: isOwned,
    );
  }

  void _showTickerBottomSheet({
    required String scannedTicker,
    required Holding? matchedHolding,
    required bool isOwned,
  }) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    scannedTicker,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isOwned ? const Color(0xFF10B981).withValues(alpha: 0.15) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isOwned ? 'In Portfolio' : 'Watchlist / New',
                      style: TextStyle(
                        color: isOwned ? const Color(0xFF10B981) : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (matchedHolding != null) ...[
                Text('Shares Owned: ${matchedHolding.shares.toStringAsFixed(2)}'),
                Text('Average Basis: \$${matchedHolding.avgCostBasis.toStringAsFixed(2)}'),
                Text(
                  'Unrealized Gain: \$${matchedHolding.totalUnrealizedGain.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: matchedHolding.isGain ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ] else ...[
                const Text('No existing lots detected in your portfolio for this asset.'),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(bottomSheetContext).pop();
                    context.push('/tax-preview/$scannedTicker');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('View Tax Impact Preview'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized || _cameraController == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Ticker'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          Center(
            child: Container(
              width: 260,
              height: 140,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF10B981), width: 2.5),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Text(
              'Align stock ticker symbol within the frame',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}