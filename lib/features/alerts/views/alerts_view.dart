// lib/features/alerts/views/alerts_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/tickriq_colors.dart';
import '../bloc/alerts_bloc.dart';
import '../models/tax_alert.dart';

class AlertsView extends StatelessWidget {
  const AlertsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        actions: [
          TextButton.icon(
            onPressed: () {
              context.read<AlertsBloc>().add(LoadDemoAlerts());
            },
            //icon: const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF14532D)),
            label: const Text(
              'Demo',
              style: TextStyle(
                color: Color(0xFF14532D),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          //onPressed: () => context.pop(),
          onPressed: () => context.go('/portfolio'), // Navigate to PortfolioView
        ),
        title: const Text('Alerts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<AlertsBloc, AlertsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.read<AlertsBloc>().add(MarkAllAlertsAsRead()),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 4),

             // ...state.alerts.map((alert) => _buildAlertCard(alert)),
             ...state.alerts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final alert = entry.value;

                  return TweenAnimationBuilder<double>(
                    key: ValueKey('${alert.id}_$index'),
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 350 + (index * 120).clamp(0, 480)),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 24 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: _buildAlertCard(alert),
                  );
                }),

              const SizedBox(height: 20),

              // Bottom Tax Advice Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF98E8C9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tax Advice',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tax season nearing in two months. You could choose a tax consultant with us today. Terms apply.',
                            style: TextStyle(fontSize: 11, color: Colors.black54, height: 1.3),
                          ),
                          const SizedBox(height: 6),
                          const Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              '1/1',
                              style: TextStyle(fontSize: 11, color: Colors.black38),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAlertCard(TaxAlert alert) {
    Color bgColor;
    Color iconColor;
    IconData icon;

    switch (alert.category) {
      case AlertCategory.washSale:
        bgColor = const Color(0xFFFFE0E2); // Light pinkish-red
        iconColor = const Color(0xFF991B1B);
        icon = Icons.error;
        break;
      case AlertCategory.longTermSoon:
        bgColor = const Color(0xFFB9F6CA); // Soft light green
        iconColor = const Color(0xFF1B5E20);
        icon = Icons.stars_rounded;
        break;
      case AlertCategory.lossHarvesting:
        bgColor = const Color(0xFFFEF9C3); // Soft pastel yellow
        iconColor = const Color(0xFF854D0E);
        icon = Icons.fast_forward;
        break;
      case AlertCategory.yearEndDeadline:
        bgColor = const Color(0xFFE5E7EB); // Soft neutral grey
        iconColor = const Color(0xFF374151);
        icon = Icons.login_rounded;
        break;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.black87),
                ),
              ),
              Text(
                alert.date,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
              if (alert.isUnread) ...[
                const SizedBox(width: 6),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: TickrColors.neonGreen,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            alert.description,
            style: const TextStyle(fontSize: 11, color: Colors.black87, height: 1.3),
          ),
        ],
      ),
    );
  }
}