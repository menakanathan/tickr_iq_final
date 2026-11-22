import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/holding.dart';
import '../repositories/firestore_portfolio_repository.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioRepository repository;
  String userId; // <-- Remove 'final' so it can update on login/logout
  StreamSubscription<List<Holding>>? _holdingsSub;

  PortfolioBloc({
    required this.repository,
    required this.userId,
  }) : super(const PortfolioLoading()) {
    on<PortfolioSubscriptionRequested>(_onSubscriptionRequested);
    on<LoadPortfolioHoldings>(_onLoadPortfolioHoldings);
    on<ChangeTimeframeInterval>(_onChangeTimeframeInterval);
    on<HoldingsUpdated>(_onHoldingsUpdated);
    on<AddHoldingLotRequested>(_onAddLotRequested);

    // Switch Firestore stream whenever the authenticated user changes
    on<SwitchPortfolioUser>((event, emit) async {
      userId = event.userId;
      emit(const PortfolioLoading());
      await _holdingsSub?.cancel();
      if (userId.isEmpty) {
        emit(const PortfolioLoaded(holdings: []));
        return;
      }
      add(const PortfolioSubscriptionRequested());
    });

    if (userId.isNotEmpty) {
      add(const PortfolioSubscriptionRequested());
    }
  }
/*
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioRepository repository;
  final String userId;
  StreamSubscription<List<Holding>>? _holdingsSub;

  PortfolioBloc({
    required this.repository,
    required this.userId,
  }) : super(const PortfolioLoading()) {
    on<PortfolioSubscriptionRequested>(_onSubscriptionRequested);
    on<LoadPortfolioHoldings>(_onLoadPortfolioHoldings);
    on<ChangeTimeframeInterval>(_onChangeTimeframeInterval);
    on<HoldingsUpdated>(_onHoldingsUpdated);
    on<AddHoldingLotRequested>(_onAddLotRequested);

    // Auto-subscribe to Firestore holdings updates
    add(const PortfolioSubscriptionRequested());
  }*/

  Future<void> _onSubscriptionRequested(
    PortfolioSubscriptionRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    await _holdingsSub?.cancel();
    _holdingsSub = repository.streamHoldings(userId).listen(
      (holdings) => add(HoldingsUpdated(holdings)),
      onError: (error) => emit(PortfolioError(error.toString())),
    );
  }

  void _onLoadPortfolioHoldings(
    LoadPortfolioHoldings event,
    Emitter<PortfolioState> emit,
  ) {
    add(const PortfolioSubscriptionRequested());
  }

  void _onChangeTimeframeInterval(
    ChangeTimeframeInterval event,
    Emitter<PortfolioState> emit,
  ) {
    emit(PortfolioLoaded(
      holdings: state.holdings,
      selectedInterval: event.interval,
    ));
  }

  void _onHoldingsUpdated(
    HoldingsUpdated event,
    Emitter<PortfolioState> emit,
  ) {
    emit(PortfolioLoaded(
      holdings: event.holdings,
      selectedInterval: state.selectedInterval,
    ));
  }

  Future<void> _onAddLotRequested(
    AddHoldingLotRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    await repository.addLot(userId, event.ticker, event.lot);
  }

  @override
  Future<void> close() {
    _holdingsSub?.cancel();
    return super.close();
  }
}