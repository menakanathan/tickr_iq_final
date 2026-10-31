// lib/features/tax_preview/bloc/tax_preview_state.dart
import 'package:equatable/equatable.dart';
import '../../settings/models/tax_profile.dart';

class TaxPreviewState extends Equatable {
  final String ticker;
  final double sharesToSell;
  final double executionPrice;
  final double proceeds;
  final double costBasis;
  final double shortTermGain;
  final double longTermGain;
  final double estimatedFederalTax;
  final double estimatedStateTax;
  final bool hasWashSaleRisk;
  final int daysUntilLongTerm;
  final String homeState;
  final double stateRate;
  final FilingStatus filingStatus;

  const TaxPreviewState({
    required this.ticker,
    required this.sharesToSell,
    required this.executionPrice,
    required this.proceeds,
    required this.costBasis,
    required this.shortTermGain,
    required this.longTermGain,
    required this.estimatedFederalTax,
    required this.estimatedStateTax,
    required this.hasWashSaleRisk,
    required this.daysUntilLongTerm,
    this.homeState = 'California',
    this.stateRate = 0.1330,
    this.filingStatus = FilingStatus.single,
  });

  double get totalEstimatedTax => estimatedFederalTax + estimatedStateTax;

  TaxPreviewState copyWith({
    String? ticker,
    double? sharesToSell,
    double? executionPrice,
    double? proceeds,
    double? costBasis,
    double? shortTermGain,
    double? longTermGain,
    double? estimatedFederalTax,
    double? estimatedStateTax,
    bool? hasWashSaleRisk,
    int? daysUntilLongTerm,
    String? homeState,
    double? stateRate,
    FilingStatus? filingStatus,
  }) {
    return TaxPreviewState(
      ticker: ticker ?? this.ticker,
      sharesToSell: sharesToSell ?? this.sharesToSell,
      executionPrice: executionPrice ?? this.executionPrice,
      proceeds: proceeds ?? this.proceeds,
      costBasis: costBasis ?? this.costBasis,
      shortTermGain: shortTermGain ?? this.shortTermGain,
      longTermGain: longTermGain ?? this.longTermGain,
      estimatedFederalTax: estimatedFederalTax ?? this.estimatedFederalTax,
      estimatedStateTax: estimatedStateTax ?? this.estimatedStateTax,
      hasWashSaleRisk: hasWashSaleRisk ?? this.hasWashSaleRisk,
      daysUntilLongTerm: daysUntilLongTerm ?? this.daysUntilLongTerm,
      homeState: homeState ?? this.homeState,
      stateRate: stateRate ?? this.stateRate,
      filingStatus: filingStatus ?? this.filingStatus,
    );
  }

  @override
  List<Object?> get props => [
        ticker,
        sharesToSell,
        executionPrice,
        proceeds,
        costBasis,
        shortTermGain,
        longTermGain,
        estimatedFederalTax,
        estimatedStateTax,
        hasWashSaleRisk,
        daysUntilLongTerm,
        homeState,
        stateRate,
        filingStatus,
      ];
}