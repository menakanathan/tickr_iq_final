import 'package:equatable/equatable.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/position.dart';

enum PortfolioStatus { initial, loading, loaded, error }

class PortfolioState extends Equatable {
  final PortfolioStatus status;
  final double totalBalance;
  final double todayChange;
  final double todayChangePercent;
  final String selectedInterval;
  final List<Position> positions;
  final List<FlSpot> chartPoints;

  const PortfolioState({
    this.status = PortfolioStatus.initial,
    this.totalBalance = 10458.75,
    this.todayChange = 234.65,
    this.todayChangePercent = 0.20,
    this.selectedInterval = '1D',
    this.positions = const [],
    this.chartPoints = const [],
  });

  PortfolioState copyWith({
    PortfolioStatus? status,
    double? totalBalance,
    double? todayChange,
    double? todayChangePercent,
    String? selectedInterval,
    List<Position>? positions,
    List<FlSpot>? chartPoints,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      totalBalance: totalBalance ?? this.totalBalance,
      todayChange: todayChange ?? this.todayChange,
      todayChangePercent: todayChangePercent ?? this.todayChangePercent,
      selectedInterval: selectedInterval ?? this.selectedInterval,
      positions: positions ?? this.positions,
      chartPoints: chartPoints ?? this.chartPoints,
    );
  }

  @override
  List<Object?> get props => [
        status,
        totalBalance,
        todayChange,
        todayChangePercent,
        selectedInterval,
        positions,
        chartPoints,
      ];
}