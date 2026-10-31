// lib/features/tax_preview/bloc/tax_preview_bloc.dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../settings/bloc/settings_bloc.dart';
import '../../settings/models/tax_profile.dart';
import 'tax_preview_event.dart';
import 'tax_preview_state.dart';

class TaxPreviewBloc extends Bloc<TaxPreviewEvent, TaxPreviewState> {
  final SettingsBloc settingsBloc;
  late final StreamSubscription _settingsSubscription;

  TaxPreviewBloc({required this.settingsBloc})
      : super(TaxPreviewState(
          ticker: 'TSLA',
          sharesToSell: 35.0,
          executionPrice: 238.40,
          proceeds: 8344.00,
          costBasis: 6288.00,
          shortTermGain: 738.00,
          longTermGain: 1318.00,
          estimatedFederalTax: 374.82,
          estimatedStateTax: (738.00 + 1318.00) * settingsBloc.state.profile.stateCapitalGainsRate,
          hasWashSaleRisk: true,
          daysUntilLongTerm: 5,
          homeState: settingsBloc.state.profile.homeState,
          stateRate: settingsBloc.state.profile.stateCapitalGainsRate,
          filingStatus: settingsBloc.state.profile.filingStatus,
        )) {
    // 1. Recalculate when user inputs new sale parameters
    on<CalculateSaleTax>(_onCalculateSaleTax);

    // 2. Recalculate when settings/tax profile changes
    on<TaxProfileChanged>(_onTaxProfileChanged);

    // 3. Listen to SettingsBloc stream
    _settingsSubscription = settingsBloc.stream.listen((settingsState) {
      add(TaxProfileChanged(settingsState.profile));
    });
  }

  void _onCalculateSaleTax(CalculateSaleTax event, Emitter<TaxPreviewState> emit) {
    final proceeds = event.shares * event.currentPrice;
    const costBasis = 6288.00;
    const shortTerm = 738.00;
    const longTerm = 1318.00;

    final fedTax = _calculateFederalTax(shortTerm, longTerm, state.filingStatus);
    final stateTax = (shortTerm + longTerm) * state.stateRate;

    emit(state.copyWith(
      ticker: event.ticker,
      sharesToSell: event.shares,
      executionPrice: event.currentPrice,
      proceeds: proceeds,
      costBasis: costBasis,
      shortTermGain: shortTerm,
      longTermGain: longTerm,
      estimatedFederalTax: fedTax,
      estimatedStateTax: stateTax,
      hasWashSaleRisk: event.ticker == 'TSLA',
      daysUntilLongTerm: 5,
    ));
  }

  void _onTaxProfileChanged(TaxProfileChanged event, Emitter<TaxPreviewState> emit) {
    final profile = event.profile;
    final totalGain = state.shortTermGain + state.longTermGain;

    // Recalculate federal & state with updated profile parameters
    final newFedTax = _calculateFederalTax(
      state.shortTermGain,
      state.longTermGain,
      profile.filingStatus,
    );
    final newStateTax = totalGain * profile.stateCapitalGainsRate;

    emit(state.copyWith(
      estimatedFederalTax: newFedTax,
      estimatedStateTax: newStateTax,
      homeState: profile.homeState,
      stateRate: profile.stateCapitalGainsRate,
      filingStatus: profile.filingStatus,
    ));
  }

  double _calculateFederalTax(double shortTerm, double longTerm, FilingStatus status) {
    // Bracket logic: Married joint has wider standard deductions/brackets
    final double ordinaryRate = status == FilingStatus.marriedJoint ? 0.22 : 0.24;
    const double longTermRate = 0.15;
    return (shortTerm * ordinaryRate) + (longTerm * longTermRate);
  }

  @override
  Future<void> close() {
    _settingsSubscription.cancel();
    return super.close();
  }
}