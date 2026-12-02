import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/holding.dart';
import '../models/holding_lot.dart';
import '../models/tax_profile.dart';

abstract class PortfolioRepository {
  Stream<List<Holding>> streamHoldings(String userId);
  Future<Holding?> getHolding(String userId, String ticker);
  Future<void> saveHolding(String userId, Holding holding);
  Future<void> deleteHolding(String userId, String ticker);

  Stream<List<HoldingLot>> streamHoldingLots(String userId, String ticker);
  Future<void> addLot(String userId, String ticker, HoldingLot lot);
  Future<void> addHoldingLot(String userId, String ticker, HoldingLot lot);

  Stream<TaxProfile?> streamTaxProfile(String userId);
  Future<void> saveTaxProfile(String userId, TaxProfile profile);
}

class FirestorePortfolioRepository implements PortfolioRepository {
  final FirebaseFirestore _firestore;

  FirestorePortfolioRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference _holdingsCol(String userId) {
    return _firestore.collection('users').doc(userId).collection('holdings');
  }

  DocumentReference _taxProfileDoc(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('settings')
        .doc('tax_profile');
  }

  @override
  Stream<List<Holding>> streamHoldings(String userId) {
    return _holdingsCol(userId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data() as Map);
        return Holding.fromFirestore(data, doc.id);
      }).toList();
    });
  }

  @override
  Future<Holding?> getHolding(String userId, String ticker) async {
    final normalizedTicker = ticker.toUpperCase();
    final doc = await _holdingsCol(userId).doc(normalizedTicker).get();
    if (!doc.exists || doc.data() == null) return null;
    final data = Map<String, dynamic>.from(doc.data() as Map);
    return Holding.fromFirestore(data, doc.id);
  }

  @override
  Future<void> saveHolding(String userId, Holding holding) async {
    final normalizedTicker = holding.ticker.toUpperCase();
    await _holdingsCol(userId).doc(normalizedTicker).set(
      holding.toFirestore(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteHolding(String userId, String ticker) async {
    final normalizedTicker = ticker.toUpperCase();
    final holdingRef = _holdingsCol(userId).doc(normalizedTicker);
    final lotsSnapshot = await holdingRef.collection('lots').get();

    final batch = _firestore.batch();
    for (final lotDoc in lotsSnapshot.docs) {
      batch.delete(lotDoc.reference);
    }
    batch.delete(holdingRef);
    await batch.commit();
  }

  @override
  Stream<TaxProfile?> streamTaxProfile(String userId) {
    return _taxProfileDoc(userId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return TaxProfile.fromFirestore(doc);
    });
  }

  @override
  Future<void> saveTaxProfile(String userId, TaxProfile profile) async {
    await _taxProfileDoc(userId).set(
      profile.toFirestore(),
      SetOptions(merge: true),
    );
  }

  @override
  Stream<List<HoldingLot>> streamHoldingLots(String userId, String ticker) {
    return _holdingsCol(userId)
        .doc(ticker.toUpperCase())
        .collection('lots')
        .orderBy('purchaseDate', descending: false) // Oldest first (FIFO)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return HoldingLot.fromFirestore(doc);
      }).toList();
    });
  }

  @override
  Future<void> addLot(String userId, String ticker, HoldingLot lot) {
    return addHoldingLot(userId, ticker, lot);
  }

  @override
  Future<void> addHoldingLot(
      String userId, String ticker, HoldingLot lot) async {
    final normalizedTicker = ticker.toUpperCase();
    final holdingRef = _holdingsCol(userId).doc(normalizedTicker);
    final lotRef = holdingRef.collection('lots').doc();

    final dynamic dynamicLot = lot;
    final double lotPrice = (dynamicLot.buyPrice ??
            dynamicLot.price ??
            dynamicLot.costBasis ??
            0.0)
        .toDouble();
    final double lotShares = (dynamicLot.shares ?? 0.0).toDouble();

    String companyName = '';
    try {
      companyName = (dynamicLot.companyName as String?) ?? '';
    } catch (_) {
      companyName = '';
    }

    await _firestore.runTransaction((transaction) async {
      // 1. ALL READS MUST COME FIRST:
      final holdingSnapshot = await transaction.get(holdingRef);

      // 2. NOW EXECUTE ALL WRITES:
      transaction.set(lotRef, lot.toFirestore());

      if (holdingSnapshot.exists && holdingSnapshot.data() != null) {
        final rawData =
            Map<String, dynamic>.from(holdingSnapshot.data() as Map);
        final currentHolding =
            Holding.fromFirestore(rawData, holdingSnapshot.id);

        final updatedShares = currentHolding.totalShares + lotShares;
        final updatedTotalCost =
            (currentHolding.totalShares * currentHolding.avgCostBasis) +
                (lotShares * lotPrice);
        final updatedAvgCost =
            updatedShares > 0 ? (updatedTotalCost / updatedShares) : 0.0;

        transaction.update(holdingRef, {
          if (companyName.isNotEmpty) 'companyName': companyName,
          'shares': updatedShares,
          'avgBuyPrice': updatedAvgCost,
          'currentPrice':
              lotPrice > 0 ? lotPrice : currentHolding.currentPrice,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        DateTime lotDate;
        try {
          lotDate = dynamicLot.buyDate ??
              dynamicLot.purchaseDate ??
              dynamicLot.date ??
              DateTime.now();
        } catch (_) {
          lotDate = DateTime.now();
        }

        final newHolding = Holding(
          id: normalizedTicker,
          ticker: normalizedTicker,
          companyName: companyName,
          shares: lotShares,
          avgBuyPrice: lotPrice,
          currentPrice: lotPrice,
          purchaseDate: lotDate,
        );
        transaction.set(holdingRef, newHolding.toFirestore());
      }
    });
  }
}