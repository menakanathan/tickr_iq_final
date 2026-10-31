// lib/features/settings/bloc/settings_event.dart
import 'package:equatable/equatable.dart';
import '../models/tax_profile.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class UpdateFilingStatus extends SettingsEvent {
  final FilingStatus status;
  const UpdateFilingStatus(this.status);
  @override
  List<Object?> get props => [status];
}

class UpdateTaxableIncome extends SettingsEvent {
  final double income;
  const UpdateTaxableIncome(this.income);
  @override
  List<Object?> get props => [income];
}

class UpdateHomeState extends SettingsEvent {
  final String stateName;
  final double rate;
  const UpdateHomeState(this.stateName, this.rate);
  @override
  List<Object?> get props => [stateName, rate];
}

class ToggleAutoLocation extends SettingsEvent {
  final bool enabled;
  const ToggleAutoLocation(this.enabled);
  @override
  List<Object?> get props => [enabled];
}

class SelectSubscriptionPlan extends SettingsEvent {
  final String plan;
  const SelectSubscriptionPlan(this.plan);
  @override
  List<Object?> get props => [plan];
}
