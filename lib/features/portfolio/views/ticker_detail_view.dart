// lib/features/portfolio/views/ticker_detail_view.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tickriq_colors.dart';
import '../../tax_preview/bloc/tax_preview_bloc.dart';
import '../../tax_preview/bloc/tax_preview_event.dart';
import '../models/position.dart';

class TickerDetailView extends StatelessWidget {
  final Position? position;

  const TickerDetailView({super.key, this.position});

  @override
  Widget build(BuildContext context) {
    final ticker = position?.ticker ?? 'TSLA';
    final company = position?.companyName ?? 'TESLA';
    final price = position?.currentPrice ?? 458.75;
    final shares = position?.shares ?? 120.0;
    final marketVal = position != null ? position!.marketValue : 8344.00;
    final totalReturn = position != null ? position!.totalReturn : 3344.00;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        children: [
          Text(ticker, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          Text(company, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            '\$${price.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Icon(Icons.arrow_drop_up, color: TickrColors.neonGreen, size: 20),
              Text(
                '\$234.65 (0.20%) Today',
                style: TextStyle(
                  color: TickrColors.neonGreen,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Ticker Interactive Chart
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 440),
                      FlSpot(1, 445),
                      FlSpot(2, 430),
                      FlSpot(3, 458.75),
                    ],
                    isCurved: true,
                    color: TickrColors.neonGreen,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Timeframe Tabs
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['LIVE', '1D', '1W', '3M', 'YTD'].map((tab) {
              final isSelected = tab == '1D';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected ? TickrColors.neonGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.black54,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Your Position Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TickrColors.lightGreenBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your position',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Shares', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(
                          shares.toStringAsFixed(0),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 10),
                        const Text('Average Cost', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        const SizedBox(height: 2),
                        const Text(
                          '\$376.00',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Market value', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(
                          '\$${marketVal.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 10),
                        const Text('Total return', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(
                          '\$${totalReturn.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Analyst Ratings Header & Segment Bar
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Analyst Ratings', style: TextStyle(fontSize: 12, color: Colors.black54)),
              Text(
                '50% Buy  9% Sell  41% Hold',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const Row(
              children: [
                Expanded(
                  flex: 50,
                  child: ColoredBox(color: TickrColors.neonGreen, child: SizedBox(height: 8)),
                ),
                Expanded(
                  flex: 9,
                  child: ColoredBox(color: TickrColors.brightRed, child: SizedBox(height: 8)),
                ),
                Expanded(
                  flex: 41,
                  child: ColoredBox(color: Colors.black26, child: SizedBox(height: 8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Volume & Sell Tax Preview CTA Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's volume", style: TextStyle(fontSize: 11, color: Colors.black54)),
                  Text('809,567', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  context.read<TaxPreviewBloc>().add(
                    CalculateSaleTax(
                      ticker: ticker,
                      shares: shares > 35 ? 35.0 : shares,
                      currentPrice: 238.40,
                    ),
                  );

                  context.push(
                    '/portfolio/ticker/$ticker/tax-preview',
                    extra: position,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: TickrColors.neonGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Sell Tax Preview', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}