// lib/features/tax_preview/views/sell_tax_preview_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tickriq_colors.dart';
import '../../portfolio/models/position.dart';
import '../bloc/tax_preview_bloc.dart';
import '../bloc/tax_preview_state.dart';

class SellTaxPreviewView extends StatelessWidget {
  final Position? position;

  const SellTaxPreviewView({super.key, this.position});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Sell Tax Preview',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<TaxPreviewBloc, TaxPreviewState>(
        builder: (context, state) {
          final displayTicker = position?.ticker ?? state.ticker;
          final displayCompany = position?.companyName ?? 'TESLA';

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            children: [
              Text(displayTicker, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              Text(displayCompany, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Estimated Tax Header Line
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Estimated tax', style: TextStyle(fontSize: 13, color: Colors.black54)),
                  Text(
                    '\$${state.totalEstimatedTax.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'If you sell ${state.sharesToSell.toInt()} shares today at \$${state.executionPrice.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 6),
              const Row(
                children: [
                  Text('Gain/Loss ', style: TextStyle(fontSize: 13, color: Colors.black54)),
                  Text(
                    '\$2050.15',
                    style: TextStyle(
                      color: TickrColors.neonGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Spacer(),
                  Text('Effective rate  ', style: TextStyle(fontSize: 13, color: Colors.black54)),
                  Text('31.5%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 16),

              // Highlight Banner: Wait 23 days to save
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TickrColors.bannerGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wait 23 days ---->  Save  \$150.87',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "On Nov 24th, every lot qualifies for long term rates ( tax = \$200.15 at today's price )",
                      style: TextStyle(fontSize: 11, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Breakdown Section
              const Text(
                'Tax breakdown',
                style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              _itemRow('Proceeds', '\$${state.proceeds.toStringAsFixed(2)}'),
              _itemRow('Cost basis', '\$${state.costBasis.toStringAsFixed(2)}'),
              _itemRow('Short-term gain', '+\$${state.shortTermGain.toStringAsFixed(2)}'),
              _itemRow('Long-term gain', '+\$${state.longTermGain.toStringAsFixed(2)}'),
              const Divider(height: 24),
              _itemRow(
                'Federal · ordinary 24% · LT 15%',
                '\$${state.estimatedFederalTax.toStringAsFixed(2)}',
              ),
              _itemRow(
                '${state.homeState} · ${(state.stateRate * 100).toStringAsFixed(2)}%',
                '\$${state.estimatedStateTax.toStringAsFixed(2)}',
              ),
              const Divider(height: 24),

              // Total Due
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Estimated Tax',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    '\$${state.totalEstimatedTax.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Legal Disclaimer
              Text(
                "Estimates use 2026 federal brackets and your state's rate. Not tax advice — confirm with a tax professional.",
                style: TextStyle(fontSize: 11, color: Colors.black.withValues(alpha: 0.45)),
              ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Widget _itemRow(String title, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, color: Colors.black87)),
          Text(amount, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}