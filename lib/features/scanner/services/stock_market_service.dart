import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import '../models/scanned_stock_detail.dart';

class StockMarketService {
  /// Fetches comprehensive metrics for a given ticker
  Future<ScannedStockDetail> getStockDetails(String symbol) async {
    // In production, connect to your financial API (Finnhub, Alpha Vantage, Polygon)
    await Future.delayed(const Duration(milliseconds: 300));

    final mockNames = {
      'AAPL': 'Apple Inc.',
      'NVDA': 'NVIDIA Corporation',
      'TSLA': 'Tesla, Inc.',
      'MSFT': 'Microsoft Corporation',
      'AMZN': 'Amazon.com, Inc.',
      'GOOGL': 'Alphabet Inc.',
    };

    final random = Random(symbol.hashCode);
    final basePrice = 50.0 + random.nextDouble() * 350.0;
    final change = (random.nextDouble() * 12.0) * (random.nextBool() ? 1 : -1);
    final changePct = (change / basePrice) * 100;

    // Generate 7-day sparkline points
    final spots = List.generate(7, (i) {
      final variation = (random.nextDouble() - 0.5) * 8.0;
      return FlSpot(i.toDouble(), basePrice + variation);
    });

    return ScannedStockDetail(
      symbol: symbol,
      companyName: mockNames[symbol] ?? '$symbol Holdings Inc.',
      currentPrice: double.parse(basePrice.toStringAsFixed(2)),
      change: double.parse(change.toStringAsFixed(2)),
      changePercent: double.parse(changePct.toStringAsFixed(2)),
      sector: 'Technology / Equity',
      analystRating: changePct >= 0 ? 'Strong Buy' : 'Hold',
      analystBuyPercent: 78.0 + random.nextInt(18),
      marketCap: 1.2 + random.nextDouble() * 2.0, // in Trillions
      peRatio: 24.5 + random.nextDouble() * 15.0,
      sparklineData: spots,
    );
  }

  /// Calculates estimated capital gains tax impact based on user tax bracket
  double calculateEstimatedTax({
    required double unrealizedGain,
    required double taxRate, // e.g. 0.15 for 15% long-term or 0.24 for short-term
  }) {
    if (unrealizedGain <= 0) return 0.0; // No tax liability on loss
    return unrealizedGain * taxRate;
  }
}