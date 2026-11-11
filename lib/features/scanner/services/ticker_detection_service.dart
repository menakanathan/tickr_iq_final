import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TickerDetectionService {
  // Regex for standard US & Global exchange symbols (e.g. AAPL, NVDA, BRK.B, $TSLA)
  static final RegExp _tickerRegex = RegExp(r'\b\$?([A-Z]{1,5}(\.[A-Z])?)\b');

  // Stop words commonly seen on TV chyrons and financial statements to exclude
  static const Set<String> _blacklist = {
    'THE', 'AND', 'FOR', 'BUY', 'SELL', 'HOLD', 'USD', 'NYSE', 'AMEX',
    'NASDAQ', 'DOW', 'SPY', 'INDEX', 'EDIT', 'VIEW', 'DATE', 'TOTAL',
    'SHARE', 'COST', 'GAIN', 'LOSS', 'CASH', 'ACCT', 'INFO', 'LIVE',
    'CNBC', 'NEWS', 'PAGE', 'EST', 'TAX', 'CALL', 'PUT', 'OPEN', 'HIGH', 'LOW'
  };

  /// Extracts unique, high-probability ticker symbols from OCR output
  List<String> extractTickers(RecognizedText recognizedText) {
    final Map<String, int> candidateScores = {};

    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final text = line.text.toUpperCase();

        // 1. Check for explicit currency prefix (e.g., "$NVDA" gets highest priority)
        final explicitMatches = RegExp(r'\$([A-Z]{1,5})\b').allMatches(text);
        for (final match in explicitMatches) {
          final symbol = match.group(1)!;
          if (!_blacklist.contains(symbol)) {
            candidateScores[symbol] = (candidateScores[symbol] ?? 0) + 5;
          }
        }

        // 2. Check general word matches
        final matches = _tickerRegex.allMatches(text);
        for (final match in matches) {
          final symbol = match.group(1)!;
          if (!_blacklist.contains(symbol) && symbol.length >= 2) {
            candidateScores[symbol] = (candidateScores[symbol] ?? 0) + 1;
          }
        }
      }
    }

    // Sort candidates by detection confidence
    final sorted = candidateScores.keys.toList()
      ..sort((a, b) => candidateScores[b]!.compareTo(candidateScores[a]!));

    return sorted.take(5).toList();
  }
}