// lib/features/scanner/views/smart_scanner_view.dart
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/theme/tickriq_colors.dart';
import '../../portfolio/bloc/portfolio_bloc.dart';
import '../../portfolio/models/position.dart';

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

  // Track discovered tickers in real time
  final Set<String> _detectedTickers = {};
  Position? _matchedPosition;

  // Catalog of tradable equities (can be backed by an external API or repository)
  final Set<String> _validTickerSymbols = {
    'TSLA', 'AAPL', 'NVDA', 'MU', 'TSM', 'INTC', 'MSFT', 'INFY', 'AMZN', 'GOOGL', 'META'
  };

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

      final backCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() => _isCameraReady = true);
      _cameraController!.startImageStream(_processCameraFrame);
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  void _processCameraFrame(CameraImage image) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final inputImage = _convertCameraImageToInputImage(image);
      if (inputImage == null) {
        _isProcessing = false;
        return;
      }

      final recognizedText = await _textRecognizer.processImage(inputImage);
      _extractTickerSymbols(recognizedText.text);
    } catch (e) {
      debugPrint('OCR Frame recognition error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  void _extractTickerSymbols(String fullText) {
    // Matches 1 to 5 capital letters representing ticker patterns
    final regex = RegExp(r'\b[A-Z]{1,5}\b');
    final matches = regex.allMatches(fullText).map((m) => m.group(0)!).toSet();

    final validMatches = matches.intersection(_validTickerSymbols);

    if (validMatches.isNotEmpty && mounted) {
      final latest = validMatches.first;

      // Check if user owns this stock in their active portfolio
      final holdings = context.read<PortfolioBloc>().state.positions;
      final owned = holdings.where((p) => p.ticker == latest);

      setState(() {
        _detectedTickers.addAll(validMatches);
        _matchedPosition = owned.isNotEmpty ? owned.first : null;
      });
    }
  }

  InputImage? _convertCameraImageToInputImage(CameraImage image) {
    final camera = _cameraController!.description;
    final sensorOrientation = camera.sensorOrientation;

    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation = _orientations[
          _cameraController!.value.deviceOrientation];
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

    // Concatenate buffer planes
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
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Live Camera Feed
          if (_isCameraReady && _cameraController != null)
            SizedBox.expand(child: CameraPreview(_cameraController!))
          else
            const Center(
              child: CircularProgressIndicator(color: TickrColors.neonGreen),
            ),

          // 2. Target Reticle Overlay
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        onPressed: () => context.pop(),
                      ),
                      const Text(
                        'Smart Camera Scanner',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  width: 280,
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: TickrColors.neonGreen, width: 2),
                  ),
                  child: const Center(
                    child: Text(
                      'Align ticker in frame\n(TV, web, statement)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        backgroundColor: Colors.black45,
                      ),
                    ),
                  ),
                ),
                const Spacer(),

                // 3. Bottom Overlay: Real-Time Results
                if (_detectedTickers.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: TickrColors.primaryGreen,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _detectedTickers.first,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _matchedPosition != null
                                  ? 'Owned Holding (${_matchedPosition!.shares.toStringAsFixed(1)} shares)'
                                  : 'Market Asset',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            if (_matchedPosition != null)
                              Text(
                                '${_matchedPosition!.isGain ? '+' : ''}\$${_matchedPosition!.totalReturn.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: _matchedPosition!.isGain
                                      ? TickrColors.neonGreen
                                      : TickrColors.brightRed,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  context.push(
                                    '/portfolio/ticker/${_detectedTickers.first}',
                                    extra: _matchedPosition,
                                  );
                                },
                                child: const Text('View Chart & Insights'),
                              ),
                            ),
                            if (_matchedPosition != null) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    context.push(
                                      '/portfolio/ticker/${_matchedPosition!.ticker}/tax-preview',
                                      extra: _matchedPosition,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: TickrColors.neonGreen,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Sell Tax Impact'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}