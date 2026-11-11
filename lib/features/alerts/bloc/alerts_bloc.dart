// lib/features/alerts/bloc/alerts_bloc.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/tax_alert.dart';

// --- Events ---
abstract class AlertsEvent extends Equatable {
  const AlertsEvent();
  @override
  List<Object?> get props => [];
}

class LoadAlerts extends AlertsEvent {}

class MarkAllAlertsAsRead extends AlertsEvent {}

class DismissAlert extends AlertsEvent {
  final String id;
  const DismissAlert(this.id);
  @override
  List<Object?> get props => [id];
}

class NewAlertReceived extends AlertsEvent {
  final TaxAlert alert;
  const NewAlertReceived(this.alert);
  @override
  List<Object?> get props => [alert];
}

// --- State ---
class AlertsState extends Equatable {
  final List<TaxAlert> alerts;

  const AlertsState({this.alerts = const []});

  int get unreadCount => alerts.where((a) => a.isUnread).length;

  AlertsState copyWith({List<TaxAlert>? alerts}) {
    return AlertsState(alerts: alerts ?? this.alerts);
  }

  @override
  List<Object?> get props => [alerts];
}

// --- BLoC ---
class AlertsBloc extends Bloc<AlertsEvent, AlertsState> {
  AlertsBloc() : super(const AlertsState()) {
    on<LoadAlerts>((event, emit) {
      final initialAlerts = [
        const TaxAlert(
          id: '1',
          title: 'WASH SALE RISK - TSLA',
          date: 'Oct 29 2026',
          description:
              'You bought TSLA within the last 30 days. Selling at a loss now would defer that loss.',
          category: AlertCategory.washSale,
          isUnread: true,
        ),
        const TaxAlert(
          id: '2',
          title: 'LONG TERM SOON - AAPL',
          date: 'Oct 29 2026',
          description:
              'AAPL turns long term in 5 days. Waiting until Nov 3, 2026 could save about \$66 on 15 shares.',
          category: AlertCategory.longTermSoon,
          isUnread: true,
        ),
        const TaxAlert(
          id: '3',
          title: 'LOSS HARVESTING - CMG',
          date: 'Oct 29 2026',
          description:
              "Harvest \$600 loss in CMG. Selling could lower this year's tax by about \$260.",
          category: AlertCategory.lossHarvesting,
          isUnread: true,
        ),
        const TaxAlert(
          id: '4',
          title: 'YEAR END DEADLINE',
          date: 'Oct 29 2026',
          description:
              '63 days left in tax year 2026. Sales must settle by Dec 31 to count toward 2026 gains and losses.',
          category: AlertCategory.yearEndDeadline,
          isUnread: true,
        ),
      ];
      emit(AlertsState(alerts: initialAlerts));
    });

    on<MarkAllAlertsAsRead>((event, emit) {
      final updated = state.alerts.map((a) => a.copyWith(isUnread: false)).toList();
      emit(state.copyWith(alerts: updated));
    });

    on<NewAlertReceived>((event, emit) {
      emit(state.copyWith(alerts: [event.alert, ...state.alerts]));
    });

    on<DismissAlert>((event, emit) {
      final filtered = state.alerts.where((a) => a.id != event.id).toList();
      emit(state.copyWith(alerts: filtered));
    });
  }
}