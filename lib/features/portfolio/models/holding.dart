import 'package:cloud_firestore/cloud_firestore.dart';

class Holding {
  final String id; // Auto-generated Firestore document ID
  final String ticker;
  final String companyName;
  final double shares;
  final double avgBuyPrice;
  final double currentPrice;
  final DateTime purchaseDate;

  Holding({
    required this.id,
    required this.ticker,
    required this.companyName,
    required this.shares,
    required this.avgBuyPrice,
    required this.currentPrice,
    required this.purchaseDate,
  });

  // Getters for BLoC and View aggregations
  double get totalShares => shares;
  double get avgCostBasis => avgBuyPrice;
  double get totalCost => shares * avgBuyPrice;
  double get totalValue => shares * currentPrice;
  double get totalCurrentValue => totalValue;

  double get unrealizedGain => totalValue - totalCost;
  double get totalUnrealizedGain => unrealizedGain;
  double get totalReturn =>
      totalCost > 0 ? (unrealizedGain / totalCost) * 100 : 0.0;
  bool get isGain => unrealizedGain >= 0;
  bool get isLongTerm =>
      DateTime.now().difference(purchaseDate).inDays > 365;

  Map<String, dynamic> toFirestore() {
    return {
      'ticker': ticker.toUpperCase(),
      'companyName': companyName,
      'shares': shares,
      'avgBuyPrice': avgBuyPrice,
      'currentPrice': currentPrice,
      'purchaseDate': Timestamp.fromDate(purchaseDate),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory Holding.fromFirestore(Map<String, dynamic> data, String id) {
    return Holding(
      id: id,
      ticker: data['ticker'] as String? ?? id,
      companyName: data['companyName'] as String? ?? '',
      shares: (data['shares'] as num?)?.toDouble() ?? 0.0,
      avgBuyPrice: (data['avgBuyPrice'] as num?)?.toDouble() ?? 0.0,
      currentPrice: (data['currentPrice'] as num?)?.toDouble() ?? 0.0,
      purchaseDate:
          (data['purchaseDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory Holding.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return Holding.fromFirestore(data, doc.id);
  }
}