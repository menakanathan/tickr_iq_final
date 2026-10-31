// lib/features/settings/bloc/settings_state.dart
import 'package:equatable/equatable.dart';
import '../models/tax_profile.dart';

class SettingsState extends Equatable {
  final TaxProfile profile;

  const SettingsState({
    this.profile = const TaxProfile(),
  });

  SettingsState copyWith({TaxProfile? profile}) {
    return SettingsState(profile: profile ?? this.profile);
  }

  @override
  List<Object?> get props => [profile];
}