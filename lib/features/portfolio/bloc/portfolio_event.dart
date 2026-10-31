// lib/features/portfolio/bloc/portfolio_event.dart
import 'package:equatable/equatable.dart';

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();
  @override
  List<Object?> get props => [];
}

class LoadPortfolioHoldings extends PortfolioEvent {}

class ChangeTimeframeInterval extends PortfolioEvent {
  final String interval; // '1D', '1W', '3M', 'YTD'
  const ChangeTimeframeInterval(this.interval);

  @override
  List<Object?> get props => [interval];
}