// lib/features/alerts/bloc/alerts_bloc.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../portfolio/models/holding.dart';
import '../models/tax_alert.dart';

// --- Events ---
abstract class AlertsEvent extends Equatable {
  const AlertsEvent();
  @override
  List<Object?> get props => [];
}

class LoadAlerts extends AlertsEvent {}

class SyncAlertsWithHoldings extends AlertsEvent {
  final List<Holding> holdings;
  const SyncAlertsWithHoldings(this.holdings);
  @override
  List<Object?> get props => [holdings];
}

class LoadDemoAlerts extends AlertsEvent {}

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
  final List<TaxAlert> _pushAlerts = [];

  AlertsBloc() : super(const AlertsState()) {
    on<LoadAlerts>((event, emit) {
      emit(AlertsState(alerts: [..._pushAlerts, _yearEndDeadlineAlert()]));
    });

  on<LoadDemoAlerts>((event, emit) {
      final demoAlerts = [
        const TaxAlert(
          id: 'demo_wash',
          title: 'WASH SALE RISK - TSLA',
          date: 'Demo',
          description:
              'You bought TSLA within the last 30 days. Selling at a loss now would defer that loss.',
          category: AlertCategory.washSale,
          isUnread: true,
        ),
        const TaxAlert(
          id: 'demo_lt',
          title: 'LONG TERM SOON - AAPL',
          date: 'Demo',
          description:
              'AAPL turns long term in 5 days. Waiting could save about \$66 on 15 shares.',
          category: AlertCategory.longTermSoon,
          isUnread: true,
        ),
        const TaxAlert(
          id: 'demo_loss',
          title: 'LOSS HARVESTING - CMG',
          date: 'Demo',
          description:
              "Harvest \$600 loss in CMG. Selling could lower this year's tax by about \$260.",
          category: AlertCategory.lossHarvesting,
          isUnread: true,
        ),
        _yearEndDeadlineAlert(),
      ];
      emit(AlertsState(alerts: [..._pushAlerts, ...demoAlerts]));
    });

    on<SyncAlertsWithHoldings>((event, emit) {
      final generated = <TaxAlert>[];
      final now = DateTime.now();

      for (final h in event.holdings) {
        final daysHeld = now.difference(h.purchaseDate).inDays;

        // 1. Wash-sale risk if bought within last 30 days
        if (daysHeld <= 30) {
          generated.add(TaxAlert(
            id: 'wash_${h.ticker}',
            title: 'WASH SALE RISK - ${h.ticker}',
            date: 'Today',
            description:
                'You bought ${h.ticker} within the last 30 days. Selling at a loss now would defer that loss.',
            category: AlertCategory.washSale,
            isUnread: true,
          ));
        }

        // 2. Approaching long-term status (335–365 days)
        if (daysHeld >= 335 && daysHeld < 365) {
          final daysLeft = 365 - daysHeld;
          generated.add(TaxAlert(
            id: 'lt_${h.ticker}',
            title: 'LONG TERM SOON - ${h.ticker}',
            date: 'Today',
            description:
                '${h.ticker} turns long term in $daysLeft days. Holding longer could lower your capital gains tax.',
            category: AlertCategory.longTermSoon,
            isUnread: true,
          ));
        }

        // 3. Tax-loss harvesting opportunity
        if (h.unrealizedGain < 0) {
          final loss = h.unrealizedGain.abs().toStringAsFixed(0);
          generated.add(TaxAlert(
            id: 'loss_${h.ticker}',
            title: 'LOSS HARVESTING - ${h.ticker}',
            date: 'Today',
            description:
                'Harvest \$$loss loss in ${h.ticker} to offset realized gains this tax year.',
            category: AlertCategory.lossHarvesting,
            isUnread: true,
          ));
        }
      }

      generated.add(_yearEndDeadlineAlert());
      emit(AlertsState(alerts: [..._pushAlerts, ...generated]));
    });

    on<MarkAllAlertsAsRead>((event, emit) {
      final updated =
          state.alerts.map((a) => a.copyWith(isUnread: false)).toList();
      emit(state.copyWith(alerts: updated));
    });

    on<NewAlertReceived>((event, emit) {
      _pushAlerts.insert(0, event.alert);
      emit(state.copyWith(alerts: [event.alert, ...state.alerts]));
    });

    on<DismissAlert>((event, emit) {
      _pushAlerts.removeWhere((a) => a.id == event.id);
      final filtered = state.alerts.where((a) => a.id != event.id).toList();
      emit(state.copyWith(alerts: filtered));
    });
  }

  TaxAlert _yearEndDeadlineAlert() {
    final now = DateTime.now();
    final yearEnd = DateTime(now.year, 12, 31);
    final daysLeft = yearEnd.difference(now).inDays.clamp(0, 366);

    return TaxAlert(
      id: 'year_end_${now.year}',
      title: 'YEAR END DEADLINE',
      date: 'Today',
      description:
          '$daysLeft days left in tax year ${now.year}. Sales must settle by Dec 31 to count toward ${now.year} gains and losses.',
      category: AlertCategory.yearEndDeadline,
      isUnread: true,
    );
  }
}