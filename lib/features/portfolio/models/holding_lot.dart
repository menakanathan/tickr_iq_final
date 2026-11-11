import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class HoldingLot extends Equatable {
  final String lotId;
  final double shares;
  final double buyPrice;
  final DateTime buyDate;

  const HoldingLot({
    required this.lotId,
    required this.shares,
    required this.buyPrice,
    required this.buyDate,
  });

  bool get isLongTerm {
    final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));
    return buyDate.isBefore(oneYearAgo);
  }

  factory HoldingLot.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return HoldingLot(
      lotId: doc.id,
      shares: (data['shares'] as num?)?.toDouble() ?? 0.0,
      buyPrice: (data['buyPrice'] as num?)?.toDouble() ?? 0.0,
      buyDate: (data['buyDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'shares': shares,
      'buyPrice': buyPrice,
      'buyDate': Timestamp.fromDate(buyDate),
    };
  }

  @override
  List<Object?> get props => [lotId, shares, buyPrice, buyDate];
}