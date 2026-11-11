// lib/features/tax_preview/data/state_tax_rates.dart
class StateTaxRates {
  // Common state capital gains / income tax approximations
  static const Map<String, double> rates = {
    'CA': 0.093, // California average marginal tier
    'NY': 0.0685, // New York
    'NJ': 0.0637, // New Jersey
    'MA': 0.050, // Massachusetts flat
    'TX': 0.000, // No state income/capital gains tax
    'FL': 0.000, // No state income/capital gains tax
    'WA': 0.070, // Washington capital gains tax on high balances
    'IL': 0.0495, // Illinois flat
    'PA': 0.0307, // Pennsylvania flat
  };

  static double getRate(String stateCode) {
    return rates[stateCode.toUpperCase()] ?? 0.05; // 5% default fallback
  }
}