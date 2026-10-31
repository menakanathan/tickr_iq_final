import 'package:equatable/equatable.dart';

enum FilingStatus { single, marriedJoint, marriedSeparate, headOfHousehold }

class TaxProfile extends Equatable {
  final FilingStatus filingStatus;
  final double estimatedTaxableIncome;
  final String homeState;
  final double stateCapitalGainsRate;
  final bool autoDetectLocation;
  final String subscriptionPlan; // 'free', 'yearly', 'monthly'

  const TaxProfile({
    this.filingStatus = FilingStatus.single,
    this.estimatedTaxableIncome = 112568.0,
    this.homeState = 'California',
    this.stateCapitalGainsRate = 0.1330,
    this.autoDetectLocation = true,
    this.subscriptionPlan = 'yearly',
  });

  TaxProfile copyWith({
    FilingStatus? filingStatus,
    double? estimatedTaxableIncome,
    String? homeState,
    double? stateCapitalGainsRate,
    bool? autoDetectLocation,
    String? subscriptionPlan,
  }) {
    return TaxProfile(
      filingStatus: filingStatus ?? this.filingStatus,
      estimatedTaxableIncome: estimatedTaxableIncome ?? this.estimatedTaxableIncome,
      homeState: homeState ?? this.homeState,
      stateCapitalGainsRate: stateCapitalGainsRate ?? this.stateCapitalGainsRate,
      autoDetectLocation: autoDetectLocation ?? this.autoDetectLocation,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
    );
  }

  @override
  List<Object?> get props => [
        filingStatus,
        estimatedTaxableIncome,
        homeState,
        stateCapitalGainsRate,
        autoDetectLocation,
        subscriptionPlan,
      ];
}