class TaxEstimate {
  final String ticker;
  final double grossProceeds;
  final double totalCostBasis;
  final double shortTermCapitalGain;
  final double longTermCapitalGain;
  final double federalTax;
  final double stateTax;
  final String stateCode;

  const TaxEstimate({
    required this.ticker,
    required this.grossProceeds,
    required this.totalCostBasis,
    required this.shortTermCapitalGain,
    required this.longTermCapitalGain,
    required this.federalTax,
    required this.stateTax,
    required this.stateCode,
  });

  double get netProfit => (shortTermCapitalGain + longTermCapitalGain) - (federalTax + stateTax);
  double get totalTaxDue => federalTax + stateTax;
}