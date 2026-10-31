import 'package:equatable/equatable.dart';

class Position extends Equatable {
  final String ticker;
  final String companyName;
  final double shares;
  final double currentPrice;
  final double totalReturn;
  final double dailyChangePercent;
  final DateTime acquisitionDate;

  const Position({
    required this.ticker,
    required this.companyName,
    required this.shares,
    required this.currentPrice,
    required this.totalReturn,
    required this.dailyChangePercent,
    required this.acquisitionDate,
  });

  double get marketValue => shares * currentPrice;
  bool get isGain => totalReturn >= 0;

  @override
  List<Object?> get props => [
        ticker,
        companyName,
        shares,
        currentPrice,
        totalReturn,
        dailyChangePercent,
        acquisitionDate,
      ];
}