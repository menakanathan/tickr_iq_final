import 'package:equatable/equatable.dart';
import '../models/holding.dart';
import '../models/holding_lot.dart';

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

class PortfolioSubscriptionRequested extends PortfolioEvent {
  const PortfolioSubscriptionRequested();
}

class LoadPortfolioHoldings extends PortfolioEvent {
  const LoadPortfolioHoldings();
}

class ChangeTimeframeInterval extends PortfolioEvent {
  final String interval;

  const ChangeTimeframeInterval(this.interval);

  @override
  List<Object?> get props => [interval];
}

class HoldingsUpdated extends PortfolioEvent {
  final List<Holding> holdings;

  const HoldingsUpdated(this.holdings);

  @override
  List<Object?> get props => [holdings];
}

class AddHoldingLotRequested extends PortfolioEvent {
  final String ticker;
  final HoldingLot lot;

  const AddHoldingLotRequested({
    required this.ticker,
    required this.lot,
  });

  @override
  List<Object?> get props => [ticker, lot];
}

class SwitchPortfolioUser extends PortfolioEvent {
  final String userId;
  const SwitchPortfolioUser(this.userId);

  @override
  List<Object?> get props => [userId];
}