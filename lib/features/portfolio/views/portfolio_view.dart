// lib/features/portfolio/views/portfolio_view.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/tickriq_colors.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';
import '../widgets/daily_news_ai_summary_card.dart';

class PortfolioView extends StatefulWidget {
  const PortfolioView({super.key});

  @override
  State<PortfolioView> createState() => _PortfolioViewState();
}

class _PortfolioViewState extends State<PortfolioView> {
  double? _touchedValue;

  @override
  void initState() {
    super.initState();
    context.read<PortfolioBloc>().add(LoadPortfolioHoldings());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocBuilder<PortfolioBloc, PortfolioState>(
          builder: (context, state) {
            final isPositive = state.todayChange >= 0;
            final displayBalance = _touchedValue ?? state.totalBalance;
            /*
            final formattedBalance = NumberFormat.currency(
              locale: 'en_US',
              symbol: '\$',
              decimalDigits: 2,
            ).format(displayBalance);
            */
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              children: [
                // Top Header: Portfolio Holdings label + Gold Card pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Portfolio  Holdings',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: TickrColors.goldCard,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.credit_card, size: 12, color: Colors.black),
                          SizedBox(width: 4),
                          Text(
                            'Gold Card',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Animated Balance Display
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: displayBalance),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, child) {
                    final formattedBalance = NumberFormat.currency(
                      locale: 'en_US',
                      symbol: '\$',
                      decimalDigits: 2,
                    ).format(animatedValue);

                    return Text(
                      formattedBalance,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                // Daily gain / loss indicator
                Row(
                  children: [
                    Icon(
                      isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      color: isPositive ? TickrColors.neonGreen : TickrColors.brightRed,
                      size: 20,
                    ),
                    Text(
                      '${isPositive ? '' : '-'}\$${state.todayChange.abs().toStringAsFixed(2)} (${state.todayChangePercent.abs().toStringAsFixed(2)} %)',
                      style: TextStyle(
                        color: isPositive ? TickrColors.neonGreen : TickrColors.brightRed,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const Text(' Today', style: TextStyle(color: Colors.black54, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 16),
                // Interactive Portfolio Main Chart
                SizedBox(
                  height: 180,
                  child: state.chartPoints.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            minY: _calculateMinY(state.chartPoints),
                            maxY: _calculateMaxY(state.chartPoints),
                            lineTouchData: LineTouchData(
                              enabled: true,
                              handleBuiltInTouches: true,
                              touchTooltipData: LineTouchTooltipData(
                                getTooltipColor: (_) => Colors.black87,
                                getTooltipItems: (touchedSpots) {
                                  return touchedSpots.map((spot) {
                                    return LineTooltipItem(
                                      '\$${spot.y.toStringAsFixed(2)}',
                                      const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    );
                                  }).toList();
                                },
                              ),
                              touchCallback: (event, response) {
                                if (!event.isInterestedForInteractions ||
                                    response == null ||
                                    response.lineBarSpots == null ||
                                    response.lineBarSpots!.isEmpty) {
                                  setState(() => _touchedValue = null);
                                  return;
                                }
                                setState(() {
                                  _touchedValue = response.lineBarSpots!.first.y;
                                });
                              },
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: state.chartPoints,
                                isCurved: true,
                                curveSmoothness: 0.25,
                                color: isPositive ? TickrColors.neonGreen : TickrColors.brightRed,
                                barWidth: 2,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      (isPositive ? TickrColors.neonGreen : TickrColors.brightRed)
                                          .withValues(alpha: 0.2),
                                      (isPositive ? TickrColors.neonGreen : TickrColors.brightRed)
                                          .withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 12),

                // Timeframe Selector Tabs
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: ['LIVE', '1D', '1W', '3M', 'YTD'].map((tab) {
                    final isSelected = state.selectedInterval == tab;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _touchedValue = null);
                        context.read<PortfolioBloc>().add(ChangeTimeframeInterval(tab));
                      },
                      child: Container(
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
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Stocks & ETFs Header
                const Row(
                  children: [
                    Text('Stocks & ETFs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 20, color: Colors.black54),
                  ],
                ),
                const SizedBox(height: 10),

                // AI Daily Market Briefing Card
                //const DailyNewsAISummaryCard(),
                const SizedBox(height: 16),
                DailyNewsAiSummaryCard(
                  portfolioTickers: state.positions.map((p) => p.ticker).toList(),
                ), 
                const SizedBox(height: 16),

                // Holdings List with Navigation to Ticker Detail
                ...state.positions.map((pos) {
                  return InkWell(
                    onTap: () {
                      context.push(
                        '/portfolio/ticker/${pos.ticker}',
                        extra: pos,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pos.ticker,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                Text(
                                  '${pos.shares.toStringAsFixed(2)} shares',
                                  style: const TextStyle(color: Colors.black54, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: SizedBox(
                              height: 24,
                              child: _buildMiniSparkline(pos.isGain),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 80,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: pos.isGain ? TickrColors.neonGreen : TickrColors.brightRed,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${pos.isGain ? '+' : ''}\$${pos.totalReturn.abs().toStringAsFixed(2)}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMiniSparkline(bool isGain) {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: isGain
                ? const [FlSpot(0, 1), FlSpot(1, 1.8), FlSpot(2, 1.2), FlSpot(3, 2.4)]
                : const [FlSpot(0, 2.4), FlSpot(1, 1.6), FlSpot(2, 1.9), FlSpot(3, 0.8)],
            isCurved: true,
            color: isGain ? TickrColors.neonGreen : TickrColors.brightRed,
            barWidth: 1.5,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  double _calculateMinY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    final minVal = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    return minVal * 0.99;
  }

  double _calculateMaxY(List<FlSpot> spots) {
    if (spots.isEmpty) return 100;
    final maxVal = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    return maxVal * 1.01;
  }
}