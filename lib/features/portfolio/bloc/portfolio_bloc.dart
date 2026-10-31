import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/position.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc() : super(const PortfolioState()) {
    on<LoadPortfolioHoldings>(_onLoadPortfolioHoldings);
    on<ChangeTimeframeInterval>(_onChangeTimeframeInterval);
  }

  void _onLoadPortfolioHoldings(
    LoadPortfolioHoldings event,
    Emitter<PortfolioState> emit,
  ) {
    emit(state.copyWith(status: PortfolioStatus.loading));

    final mockPositions = [
      Position(
        ticker: 'AAPL',
        companyName: 'Apple Inc',
        shares: 92.10,
        currentPrice: 238.40,
        totalReturn: 890.44,
        dailyChangePercent: 2.5,
        acquisitionDate: DateTime(2025, 11, 3),
      ),
      Position(
        ticker: 'INTC',
        companyName: 'Intel Corp',
        shares: 12.10,
        currentPrice: 24.12,
        totalReturn: 145.44,
        dailyChangePercent: -0.4,
        acquisitionDate: DateTime(2026, 2, 10),
      ),
      Position(
        ticker: 'MU',
        companyName: 'Micron Technology',
        shares: 42.10,
        currentPrice: 104.50,
        totalReturn: 223.65,
        dailyChangePercent: 1.2,
        acquisitionDate: DateTime(2025, 8, 15),
      ),
      Position(
        ticker: 'MSFT',
        companyName: 'Microsoft Corp',
        shares: 19.10,
        currentPrice: 428.10,
        totalReturn: 200.88,
        dailyChangePercent: 0.8,
        acquisitionDate: DateTime(2026, 1, 14),
      ),
      Position(
        ticker: 'TSLA',
        companyName: 'Tesla Inc',
        shares: 29.15,
        currentPrice: 234.65,
        totalReturn: -112.25,
        dailyChangePercent: 0.20,
        acquisitionDate: DateTime(2026, 10, 10),
      ),
      Position(
        ticker: 'INFY',
        companyName: 'Infosys Ltd',
        shares: 21.15,
        currentPrice: 18.20,
        totalReturn: -594.17,
        dailyChangePercent: -1.8,
        acquisitionDate: DateTime(2025, 5, 20),
      ),
    ];

    final initialSpots = _generateSpotsForInterval('1D');

    emit(state.copyWith(
      status: PortfolioStatus.loaded,
      positions: mockPositions,
      chartPoints: initialSpots,
      selectedInterval: '1D',
      totalBalance: 10458.75,
      todayChange: 234.65,
      todayChangePercent: 0.20,
    ));
  }

  void _onChangeTimeframeInterval(
    ChangeTimeframeInterval event,
    Emitter<PortfolioState> emit,
  ) {
    final spots = _generateSpotsForInterval(event.interval);
    final stats = _computeIntervalStats(event.interval, state.totalBalance);

    emit(state.copyWith(
      selectedInterval: event.interval,
      chartPoints: spots,
      todayChange: stats.change,
      todayChangePercent: stats.changePercent,
    ));
  }

  List<FlSpot> _generateSpotsForInterval(String interval) {
    switch (interval) {
      case 'LIVE':
        return const [
          FlSpot(0, 10420.0),
          FlSpot(1, 10435.5),
          FlSpot(2, 10410.0),
          FlSpot(3, 10440.0),
          FlSpot(4, 10458.75),
        ];
      case '1D':
        return const [
          FlSpot(0, 10224.10),
          FlSpot(1, 10280.50),
          FlSpot(2, 10260.00),
          FlSpot(3, 10340.20),
          FlSpot(4, 10390.80),
          FlSpot(5, 10458.75),
        ];
      case '1W':
        return const [
          FlSpot(0, 9980.00),
          FlSpot(1, 10120.00),
          FlSpot(2, 10050.40),
          FlSpot(3, 10210.00),
          FlSpot(4, 10380.00),
          FlSpot(5, 10458.75),
        ];
      case '3M':
        return const [
          FlSpot(0, 9150.00),
          FlSpot(1, 9420.00),
          FlSpot(2, 9890.00),
          FlSpot(3, 9700.00),
          FlSpot(4, 10180.00),
          FlSpot(5, 10458.75),
        ];
      case 'YTD':
        return const [
          FlSpot(0, 8400.00),
          FlSpot(1, 8950.00),
          FlSpot(2, 9200.00),
          FlSpot(3, 9600.00),
          FlSpot(4, 10100.00),
          FlSpot(5, 10458.75),
        ];
      default:
        return const [FlSpot(0, 10458.75)];
    }
  }

  ({double change, double changePercent}) _computeIntervalStats(
    String interval,
    double currentBalance,
  ) {
    double previous;
    switch (interval) {
      case 'LIVE':
        previous = 10420.0;
        break;
      case '1D':
        previous = 10224.10;
        break;
      case '1W':
        previous = 9980.00;
        break;
      case '3M':
        previous = 9150.00;
        break;
      case 'YTD':
        previous = 8400.00;
        break;
      default:
        previous = currentBalance;
    }
    final change = currentBalance - previous;
    final percent = (change / previous) * 100;
    return (change: change, changePercent: percent);
  }
}