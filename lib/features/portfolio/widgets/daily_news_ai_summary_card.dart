import 'package:ai_typing_indicator/ai_typing_indicator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DailyNewsAiSummaryCard extends StatefulWidget {
  final List<String> portfolioTickers;

  const DailyNewsAiSummaryCard({
    super.key,
    this.portfolioTickers = const [],
  });

  @override
  State<DailyNewsAiSummaryCard> createState() => _DailyNewsAiSummaryCardState();
}

class _DailyNewsAiSummaryCardState extends State<DailyNewsAiSummaryCard> {
  late Stream<String> _newsStream;
  bool _isDone = false;

  static const Color brandGreen = Color(0xFF14532D);

  @override
  void initState() {
    super.initState();
    _newsStream = _generateDailyNewsStream();
  }

  @override
  void didUpdateWidget(covariant DailyNewsAiSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.portfolioTickers, widget.portfolioTickers)) {
      _refreshBriefing();
    }
  }

  Stream<String> _generateDailyNewsStream() async* {
    final String briefing;

    if (widget.portfolioTickers.isEmpty) {
      briefing =
          'Welcome to TickrIQ! You currently have no holdings in your portfolio. '
          'Broad US markets are trading steady today. Tap the scanner or search '
          'bar to add your first stock and unlock personalized earnings news, '
          'wash-sale checks, and capital gains previews.';
    } else {
      final tickers = widget.portfolioTickers.join(', ');
      final primary = widget.portfolioTickers.first;
      briefing =
          'Daily AI Briefing for $tickers: Equities are seeing active volume '
          'today. Keep an eye on $primary price momentum, and review any lots '
          'bought within the last 30 days to avoid wash-sale deferrals before '
          'the Dec 31 tax deadline.';
    }

    final tokens = briefing.split(' ');
    for (int i = 0; i < tokens.length; i++) {
      await Future.delayed(const Duration(milliseconds: 55));
      yield i == tokens.length - 1 ? tokens[i] : '${tokens[i]} ';
    }
  }

  void _refreshBriefing() {
    setState(() {
      _isDone = false;
      _newsStream = _generateDailyNewsStream();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: brandGreen, size: 18),
                SizedBox(width: 6),
                Text(
                  'AI Daily Market Brief',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: _refreshBriefing,
              icon: const Icon(Icons.refresh, size: 16, color: brandGreen),
              label: Text(
                _isDone ? 'Refresh' : 'Generating...',
                style: const TextStyle(color: brandGreen, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        StreamingTextBox(
          tokenStream: _newsStream,
          cursorColor: brandGreen,
          textStyle: const TextStyle(fontSize: 14),
          onCompleted: () {
            if (mounted) setState(() => _isDone = true);
          },
        ),
      ],
    );
  }
}