import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/holding.dart';

class PortfolioSeeder {
  static const String _yahooBase =
      'https://query1.finance.yahoo.com/v8/finance/chart';

  static Future<double> fetchLivePrice(String ticker, double fallbackPrice) async {
    try {
      final uri = Uri.parse('$_yahooBase/$ticker?interval=1d&range=1d');
      final res = await http.get(
        uri,
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final meta = data['chart']['result'][0]['meta'];
        return (meta['regularMarketPrice'] as num).toDouble();
      }
    } catch (_) {
      // Fall back if offline or rate limited
    }
    return fallbackPrice;
  }

  static Future<void> seedUserPortfolio({
    required String userId,
    bool overwriteExisting = false,
  }) async {
    final firestore = FirebaseFirestore.instance;
    final holdingsCollection = firestore
        .collection('users')
        .doc(userId)
        .collection('holdings');

    final existing = await holdingsCollection.limit(1).get();
    if (existing.docs.isNotEmpty && !overwriteExisting) {
      return;
    }

    final initialLots = [
      {'ticker': 'AAPL', 'shares': 15.0, 'buyPrice': 182.50, 'estPrice': 225.00, 'daysAgo': 120},
      {'ticker': 'NVDA', 'shares': 35.0, 'buyPrice': 112.00, 'estPrice': 138.00, 'daysAgo': 60},
      {'ticker': 'MSFT', 'shares': 10.0, 'buyPrice': 405.00, 'estPrice': 428.00, 'daysAgo': 90},
      {'ticker': 'MU', 'shares': 20.0, 'buyPrice': 345.00, 'estPrice': 700.00, 'daysAgo': 90},
      {'ticker': 'SPCX', 'shares': 30.0, 'buyPrice': 134.00, 'estPrice': 240.00, 'daysAgo': 90},
      {'ticker': 'TSLA', 'shares': 50.0, 'buyPrice': 405.00, 'estPrice': 560.00, 'daysAgo': 360},
      {'ticker': 'TSMC', 'shares': 40.0, 'buyPrice': 286.00, 'estPrice': 428.00, 'daysAgo': 90},
      {'ticker': 'CMG', 'shares': 50.0, 'buyPrice': 235.00, 'estPrice': 240.00, 'daysAgo': 30},
    ];

    final batch = firestore.batch();

    for (final lot in initialLots) {
      final ticker = lot['ticker'] as String;
      final shares = (lot['shares'] as num).toDouble();
      final buyPrice = (lot['buyPrice'] as num).toDouble();
      final estPrice = (lot['estPrice'] as num).toDouble();
      final daysAgo = lot['daysAgo'] as int;

      final currentPrice = await fetchLivePrice(ticker, estPrice);

      final holding = Holding(
        id: ticker,
        ticker: ticker,
        companyName: '',
        shares: shares,
        avgBuyPrice: buyPrice,
        currentPrice: currentPrice,
        purchaseDate: DateTime.now().subtract(Duration(days: daysAgo)),
      );

      final docRef = holdingsCollection.doc(ticker);
      batch.set(docRef, holding.toFirestore());
    }

    batch.set(
      firestore.collection('users').doc(userId),
      {
        'lastPortfolioSync': FieldValue.serverTimestamp(),
        'initialized': true,
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }
}