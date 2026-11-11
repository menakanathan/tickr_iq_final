// lib/features/settings/views/settings_tax_profile_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/tickriq_colors.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../models/tax_profile.dart';
import '../../../core/services/location_tax_service.dart';
import '../../tax_preview/data/state_tax_rates.dart';
import '../widgets/animated_subscription_card.dart';

class SettingsTaxProfileView extends StatefulWidget {
  const SettingsTaxProfileView({super.key});

  @override
  State<SettingsTaxProfileView> createState() => _SettingsTaxProfileViewState();
}

class _SettingsTaxProfileViewState extends State<SettingsTaxProfileView> {
  late final TextEditingController _incomeController;

  // Supported dropdown states with 2-letter codes matching LocationTaxService
  static const Map<String, String> _stateOptions = {
    'CA': 'California',
    'NY': 'New York',
    'TX': 'Texas',
    'WA': 'Washington',
    'FL': 'Florida',
    'MA': 'Massachusetts',
    'NJ': 'New Jersey',
    'IL': 'Illinois',
    'PA': 'Pennsylvania',
  };

  @override
  void initState() {
    super.initState();
    final currentIncome =
        context.read<SettingsBloc>().state.profile.estimatedTaxableIncome;
    _incomeController =
        TextEditingController(text: currentIncome.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  String _normalizeToCode(String rawState) {
    if (_stateOptions.containsKey(rawState.toUpperCase())) {
      return rawState.toUpperCase();
    }
    // If incoming state is full name, convert to 2-letter code
    for (final entry in _stateOptions.entries) {
      if (entry.value.toLowerCase() == rawState.toLowerCase()) {
        return entry.key;
      }
    }
    return 'CA'; // Default fallback
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/portfolio'); // Safe fallback to portfolio holdings
            }
          },
        ),
        title: const Text('Settings',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              onTap: () {
                context.read<AuthBloc>().add(LogoutRequested());
                context.go('/auth/login');
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: TickrColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.exit_to_app, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final profile = state.profile;
          final normalizedStateCode = _normalizeToCode(profile.homeState);

          return ListView(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            children: [
              // Top Card: Tax Profile
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Text(
                        'Tax Profile',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black45),
                      ),
                    ),
                    // Filing Status Row
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 6.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Filing status',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                          Container(
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFD1D5DB)),
                            ),
                            child: Row(
                              children: [
                                _statusPill(
                                  label: 'Single',
                                  isSelected:
                                      profile.filingStatus == FilingStatus.single,
                                  showCheck: true,
                                  onTap: () => context.read<SettingsBloc>().add(
                                      const UpdateFilingStatus(
                                          FilingStatus.single)),
                                ),
                                _statusPill(
                                  label: 'Married, joint',
                                  isSelected: profile.filingStatus ==
                                      FilingStatus.marriedJoint,
                                  showCheck: false,
                                  onTap: () => context.read<SettingsBloc>().add(
                                      const UpdateFilingStatus(
                                          FilingStatus.marriedJoint)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                        height: 20,
                        indent: 16,
                        endIndent: 16,
                        color: Color(0xFFF3F4F6)),
                    // Estimated Taxable Income Row
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 4.0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Estimated taxable\nincome',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ),
                          SizedBox(
                            width: 130,
                            child: TextField(
                              controller: _incomeController,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                              decoration: const InputDecoration(
                                prefixText: '\$',
                                isDense: true,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 4),
                                border: InputBorder.none,
                              ),
                              onSubmitted: (val) {
                                final parsed =
                                    double.tryParse(val.replaceAll(',', ''));
                                if (parsed != null) {
                                  context
                                      .read<SettingsBloc>()
                                      .add(UpdateTaxableIncome(parsed));
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                        height: 20,
                        indent: 16,
                        endIndent: 16,
                        color: Color(0xFFF3F4F6)),
                    // Home State & GPS Detection Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Home state',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFF3F4F6),
                              foregroundColor: Colors.black87,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            icon: const Icon(Icons.my_location,
                                size: 14, color: Colors.black87),
                            label: const Text('Detect via GPS',
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w500)),
                            onPressed: () async {
                              final detectedState =
                                  await LocationTaxService.detectCurrentStateCode();
                              if (detectedState != null && context.mounted) {
                                final rate = StateTaxRates.getRate(detectedState);
                                final stateName =
                                    _stateOptions[detectedState] ?? detectedState;

                                context.read<SettingsBloc>().add(
                                      UpdateHomeState(stateName, rate),
                                    );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Detected $stateName ($detectedState): ${(rate * 100).toStringAsFixed(2)}% Tax applied'),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Green Dropdown Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: TickrColors.neonGreen,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              // Guaranteed to match one of the items
                              value: _stateOptions.containsKey(normalizedStateCode)
                                  ? normalizedStateCode
                                  : 'CA',
                              dropdownColor: Colors.white,
                              icon: const Icon(Icons.keyboard_arrow_down,
                                  color: Colors.white),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              items: _stateOptions.entries.map((entry) {
                                return DropdownMenuItem<String>(
                                  value: entry.key,
                                  child: Text(
                                    entry.value,
                                    style: const TextStyle(color: Colors.black87),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  final stateName = _stateOptions[val] ?? val;
                                  final rate = StateTaxRates.getRate(val);
                                  context
                                      .read<SettingsBloc>()
                                      .add(UpdateHomeState(stateName, rate));
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Detection Callout
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14.0),
                        child: Text(
                          '${profile.homeState}: up to ${(profile.stateCapitalGainsRate * 100).toStringAsFixed(2)}% on capital gains.\nDetected from your location.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              // Animated Subscription Card
              AnimatedSubscriptionCard(
                currentPlan: profile.subscriptionPlan,
                onPlanSelected: (plan) {
                  context.read<SettingsBloc>().add(SelectSubscriptionPlan(plan));
                },
              ), 
              // Bottom Card: Subscription Tiers
              /*Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subscription',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        Text(
                          profile.subscriptionPlan == 'yearly'
                              ? 'Yearly'
                              : (profile.subscriptionPlan == 'monthly'
                                  ? 'Monthly'
                                  : 'Free tier'),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '[5 scans, 10 Portfolio Holdings and 3 Tax Previews a month]',
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    // Yearly radio option
                    InkWell(
                      onTap: () => context
                          .read<SettingsBloc>()
                          .add(const SelectSubscriptionPlan('yearly')),
                      child: Row(
                        children: [
                          Icon(
                            profile.subscriptionPlan == 'yearly'
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                            color: Colors.black87,
                          ),
                          const SizedBox(width: 8),
                          const Text('Yearly',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(width: 14),
                          const Text(
                            'Save 37%',
                            style: TextStyle(
                                color: TickrColors.neonGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                          const Spacer(),
                          const Text('\$49.99/year',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Padding(
                      padding:
                          EdgeInsets.only(left: 26.0, top: 4.0, bottom: 12.0),
                      child: Text(
                        '[Unlimited scans, Unlimited Portfolio Holdings and Tax Previews]',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ),
                    // Monthly radio option
                    InkWell(
                      onTap: () => context
                          .read<SettingsBloc>()
                          .add(const SelectSubscriptionPlan('monthly')),
                      child: Row(
                        children: [
                          Icon(
                            profile.subscriptionPlan == 'monthly'
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                            color: Colors.black87,
                          ),
                          const SizedBox(width: 8),
                          const Text('Monthly',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          const Spacer(),
                          const Text('\$7.99/month',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              */
              const SizedBox(height: 24),

              // Apply Button
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Settings updated successfully')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC7CDD4),
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Apply',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Widget _statusPill({
    required String label,
    required bool isSelected,
    required bool showCheck,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3F4F6) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            if (showCheck && isSelected) ...[
              const Icon(Icons.check, size: 14, color: Colors.black87),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}