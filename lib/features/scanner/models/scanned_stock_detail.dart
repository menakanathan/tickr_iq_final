import 'package:fl_chart/fl_chart.dart';

class ScannedStockDetail {
  final String symbol;
  final String companyName;
  final double currentPrice;
  final double change;
  final double changePercent;
  final String sector;
  final String analystRating; // e.g. "Strong Buy", "Moderate Buy"
  final double analystBuyPercent;
  final double marketCap;
  final double peRatio;
  final List<FlSpot> sparklineData;

  const ScannedStockDetail({
    required this.symbol,
    required this.companyName,
    required this.currentPrice,
    required this.change,
    required this.changePercent,
    required this.sector,
    required this.analystRating,
    required this.analystBuyPercent,
    required this.marketCap,
    required this.peRatio,
    required this.sparklineData,
  });
}