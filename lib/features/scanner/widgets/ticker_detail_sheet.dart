import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/scanned_stock_detail.dart';
import '../services/stock_market_service.dart';
import 'package:go_router/go_router.dart';

class TickerDetailSheet extends StatelessWidget {
  final ScannedStockDetail stock;
  final double? ownedShares;
  final double? avgCostBasis;
  final double taxRate;
  final void Function(ScannedStockDetail stock)? onAddToPortfolio;

  const TickerDetailSheet({
    super.key,
    required this.stock,
    this.ownedShares,
    this.avgCostBasis,
    this.taxRate = 0.20,
    this.onAddToPortfolio,
  });

  static const Color brandGreen = Color(0xFF14532D);

  @override
  Widget build(BuildContext context) {
    final isPositive = stock.change >= 0;
    final trendColor = isPositive ? const Color(0xFF15803D) : const Color(0xFFB91C1C);

    final bool isOwned = ownedShares != null && ownedShares! > 0 && avgCostBasis != null;
    final double unrealizedGain = isOwned ? (stock.currentPrice - avgCostBasis!) * ownedShares! : 0.0;
    final double estTax = isOwned
        ? StockMarketService().calculateEstimatedTax(unrealizedGain: unrealizedGain, taxRate: taxRate)
        : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),

          // Symbol, Name & Live Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stock.symbol, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text(stock.companyName, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('\$${stock.currentPrice.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(
                    '${isPositive ? '+' : ''}${stock.change.toStringAsFixed(2)} (${stock.changePercent.toStringAsFixed(2)}%)',
                    style: TextStyle(color: trendColor, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Performance Sparkline Chart
          SizedBox(
            height: 90,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: stock.sparklineData,
                    isCurved: true,
                    color: trendColor,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: trendColor.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Market Insights
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _metricTile('Consensus', stock.analystRating),
              _metricTile('Buy Rating', '${stock.analystBuyPercent.toInt()}%'),
              _metricTile('Market Cap', '\$${stock.marketCap.toStringAsFixed(1)}T'),
              _metricTile('P/E Ratio', stock.peRatio.toStringAsFixed(1)),
            ],
          ),
          const Divider(height: 28),

          // Position & Estimated Tax Impact
          if (isOwned) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Position & Tax Impact',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Shares: ${ownedShares!.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12)),
                      Text('Cost: \$${avgCostBasis!.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                      Text(
                        'P/L: ${unrealizedGain >= 0 ? '+' : ''}\$${unrealizedGain.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: unrealizedGain >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Est. Tax Impact on Sale: \$${estTax.toStringAsFixed(2)} (${(taxRate * 100).toInt()}% rate)',
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Add / Update Portfolio Button
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_chart_rounded, size: 20),
              label: Text(
                isOwned ? 'Update Portfolio Position' : 'Add to Portfolio Dashboard',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: brandGreen,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              onPressed: () {
                onAddToPortfolio?.call(stock);
                Navigator.of(context).pop();
                context.go('/portfolio');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${stock.symbol} added to portfolio!'),
                    backgroundColor: brandGreen,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}