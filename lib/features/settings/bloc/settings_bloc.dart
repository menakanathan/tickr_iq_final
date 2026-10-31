// lib/features/settings/bloc/settings_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(const SettingsState()) {
    on<UpdateFilingStatus>((event, emit) {
      emit(state.copyWith(
        profile: state.profile.copyWith(filingStatus: event.status),
      ));
    });

    on<UpdateTaxableIncome>((event, emit) {
      emit(state.copyWith(
        profile: state.profile.copyWith(estimatedTaxableIncome: event.income),
      ));
    });

    on<UpdateHomeState>((event, emit) {
      emit(state.copyWith(
        profile: state.profile.copyWith(
          homeState: event.stateName,
          stateCapitalGainsRate: event.rate,
        ),
      ));
    });

    on<ToggleAutoLocation>((event, emit) {
      emit(state.copyWith(
        profile: state.profile.copyWith(
          autoDetectLocation: event.enabled,
          homeState: event.enabled ? 'California' : state.profile.homeState,
          stateCapitalGainsRate: event.enabled ? 0.1330 : state.profile.stateCapitalGainsRate,
        ),
      ));
    });

    on<SelectSubscriptionPlan>((event, emit) {
      emit(state.copyWith(
        profile: state.profile.copyWith(subscriptionPlan: event.plan),
      ));
    });
  }
}