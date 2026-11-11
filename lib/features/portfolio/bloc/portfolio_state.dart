import 'package:equatable/equatable.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/holding.dart';

abstract class PortfolioState extends Equatable {
  final List<Holding> holdings;
  final String selectedInterval;

  const PortfolioState({
    this.holdings = const [],
    this.selectedInterval = '1D',
  });

  // Alias for views referencing 'positions'
  List<Holding> get positions => holdings;

  double get totalPortfolioValue =>
      holdings.fold(0.0, (sum, item) => sum + item.totalCurrentValue);

  // Alias for views referencing 'totalBalance'
  double get totalBalance => totalPortfolioValue;

  double get totalCost =>
      holdings.fold(0.0, (sum, item) => sum + item.totalCost);

  double get todayChange => totalPortfolioValue - totalCost;

  double get todayChangePercent {
    if (totalCost == 0.0) return 0.0;
    return (todayChange / totalCost) * 100;
  }

  // Pre-calculated chart points so fl_chart always receives valid coordinates
  List<FlSpot> get chartPoints {
    if (holdings.isEmpty) {
      return const [
        FlSpot(0, 100),
        FlSpot(1, 100),
      ];
    }
    final base = totalCost > 0 ? totalCost : 100.0;
    final curr = totalPortfolioValue > 0 ? totalPortfolioValue : 100.0;
    return [
      FlSpot(0, base * 0.98),
      FlSpot(1, base * 0.99),
      FlSpot(2, base),
      FlSpot(3, (base + curr) / 2),
      FlSpot(4, curr),
    ];
  }

  @override
  List<Object?> get props => [holdings, selectedInterval];
}

class PortfolioLoading extends PortfolioState {
  const PortfolioLoading({super.holdings, super.selectedInterval});
}

class PortfolioLoaded extends PortfolioState {
  const PortfolioLoaded({
    required super.holdings,
    super.selectedInterval = '1D',
  });

  PortfolioLoaded copyWith({
    List<Holding>? holdings,
    String? selectedInterval,
  }) {
    return PortfolioLoaded(
      holdings: holdings ?? this.holdings,
      selectedInterval: selectedInterval ?? this.selectedInterval,
    );
  }
}

class PortfolioError extends PortfolioState {
  final String message;

  const PortfolioError(this.message, {super.holdings, super.selectedInterval});

  @override
  List<Object?> get props => [message, holdings, selectedInterval];
}