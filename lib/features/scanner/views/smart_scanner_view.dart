import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../portfolio/bloc/portfolio_bloc.dart';
import '../../portfolio/bloc/portfolio_event.dart';
import '../../portfolio/models/holding_lot.dart';
import '../services/stock_market_service.dart';
import '../services/ticker_detection_service.dart';
import '../widgets/ticker_detail_sheet.dart';
import 'package:go_router/go_router.dart';

class SmartScannerView extends StatefulWidget {
  const SmartScannerView({super.key});

  @override
  State<SmartScannerView> createState() => _SmartScannerViewState();
}

class _SmartScannerViewState extends State<SmartScannerView> {
  CameraController? _cameraController;
  final TextRecognizer _textRecognizer = TextRecognizer();
  final TickerDetectionService _detectionService = TickerDetectionService();
  final StockMarketService _marketService = StockMarketService();

  bool _isProcessing = false;
  List<String> _detectedTickers = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    final camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    await _cameraController!.initialize();
    if (!mounted) return;

    _startStream();
    setState(() {});
  }

  void _startStream() {
    if (_cameraController != null &&
        _cameraController!.value.isInitialized &&
        !_cameraController!.value.isStreamingImages) {
      _cameraController!.startImageStream(_processCameraFrame);
    }
  }

  Future<void> _stopStream() async {
    if (_cameraController != null &&
        _cameraController!.value.isInitialized &&
        _cameraController!.value.isStreamingImages) {
      try {
        await _cameraController!.stopImageStream();
      } catch (_) {}
    }
  }

  void _processCameraFrame(CameraImage image) async {
    if (_isProcessing || !mounted || image.planes.isEmpty) return;
    _isProcessing = true;

    try {
      final inputImage = _buildInputImage(image);
      if (inputImage == null) return;

      final recognizedText = await _textRecognizer.processImage(inputImage);
      final tickers = _detectionService.extractTickers(recognizedText);

      if (tickers.isNotEmpty && mounted) {
        setState(() {
          _detectedTickers = tickers;
        });
      }
    } catch (_) {
      // Ignore transient frame parsing errors
    } finally {
      _isProcessing = false;
    }
  }

  InputImage? _buildInputImage(CameraImage image) {
    if (_cameraController == null || image.planes.isEmpty) return null;
    final camera = _cameraController!.description;
    final sensorOrientation = camera.sensorOrientation;
    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation) ?? InputImageRotation.rotation0deg;
    final format = InputImageFormatValue.fromRawValue(image.format.raw) ?? InputImageFormat.nv21;

    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

 Future<void> _onTickerSelected(String ticker) async {
    await _stopStream();
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF14532D))),
    );

    final details = await _marketService.getStockDetails(ticker.toUpperCase().trim());
    if (!mounted) return;
    Navigator.of(context).pop();
    
    if (!mounted) return;
    final portfolioState = context.read<PortfolioBloc>().state;
    final dynamic existingHolding = portfolioState.holdings
        .where((h) => h.ticker.toUpperCase() == details.symbol.toUpperCase())
        .firstOrNull;

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TickerDetailSheet(
        stock: details,
        ownedShares: (existingHolding != null) ? existingHolding.totalShares as double? : null,
        avgCostBasis: (existingHolding != null && existingHolding.totalShares > 0)
            ? (existingHolding.totalCost / existingHolding.totalShares) as double?
            : null,
        onAddToPortfolio: (stock) {
          context.read<PortfolioBloc>().add(
                AddHoldingLotRequested(
                  ticker: stock.symbol.toUpperCase(),
                  lot: HoldingLot(
                    lotId: 'lot_${DateTime.now().millisecondsSinceEpoch}',
                    shares: 10.0,
                    buyPrice: stock.currentPrice,
                    buyDate: DateTime.now(),
                  ),
                ),
              );
        },
      ),
    );

    if (!mounted) return;

    if (added == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${details.symbol} added to your portfolio!'),
          backgroundColor: const Color(0xFF14532D),
        ),
      );
      context.go('/portfolio');
    } else {
      _startStream();
    }
  }

  void _showManualInputDialog() async {
    await _stopStream();
    if (!mounted) return;

    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter Ticker Symbol'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'e.g. AAPL, NVDA, TSLA'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _startStream();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF14532D)),
            onPressed: () {
              final text = controller.text.trim();
              Navigator.pop(ctx);
              if (text.isNotEmpty) _onTickerSelected(text);
            },
            child: const Text('Inspect Stock', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _isProcessing = true;
    _stopStream();
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),

          // Viewfinder box
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white30, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 140),
          ),

          // Header
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Text(
                      'Smart Ticker Scan',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.keyboard, color: Colors.white),
                      onPressed: _showManualInputDialog,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Controls & Ticker Chips
          Positioned(
            bottom: 28,
            left: 16,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_detectedTickers.isNotEmpty) ...[
                  const Text(
                    'Tap a recognized symbol to inspect:',
                    style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: _detectedTickers.map((ticker) {
                      return ActionChip(
                        elevation: 4,
                        backgroundColor: const Color(0xFF14532D),
                        label: Text(
                          ticker,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        avatar: const Icon(Icons.auto_awesome, color: Colors.amberAccent, size: 16),
                        onPressed: () => _onTickerSelected(ticker),
                      );
                    }).toList(),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                    child: const Text(
                      'Align ticker from screen, paper, or statement',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Emulator Quick-Test Chips
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Quick Test: ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      for (final sym in ['NVDA', 'AAPL', 'TSLA'])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ActionChip(
                            backgroundColor: const Color(0xFF14532D),
                            label: Text(
                              sym,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () => _onTickerSelected(sym),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    icon: const Icon(Icons.edit, color: Colors.white70, size: 14),
                    label: const Text('Enter Symbol Manually', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    onPressed: _showManualInputDialog,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}