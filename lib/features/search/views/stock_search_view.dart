// lib/features/search/views/stock_search_view.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../portfolio/models/position.dart';

class StockSearchItem {
  final String ticker;
  final String name;
  final double price;
  final double changePercent;

  const StockSearchItem({
    required this.ticker,
    required this.name,
    required this.price,
    required this.changePercent,
  });
}

class StockSearchView extends StatefulWidget {
  const StockSearchView({super.key});

  @override
  State<StockSearchView> createState() => _StockSearchViewState();
}

class _StockSearchViewState extends State<StockSearchView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  // Mock catalog matching the wireframe
  final List<StockSearchItem> _catalog = const [
    StockSearchItem(ticker: 'TSLA', name: 'Tesla', price: 234.65, changePercent: 0.20),
    StockSearchItem(ticker: 'MU', name: 'Micron technology', price: 104.50, changePercent: 1.20),
    StockSearchItem(ticker: 'TSMC', name: 'Taiwan Semiconductor Manufacturing', price: 168.20, changePercent: -1.50),
    StockSearchItem(ticker: 'AAPL', name: 'Apple Inc', price: 238.40, changePercent: 2.50),
    StockSearchItem(ticker: 'NVDA', name: 'NVIDIA', price: 194.79, changePercent: 5.10),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _catalog.where((item) {
      if (_query.isEmpty) return false;
      final q = _query.toLowerCase();
      return item.ticker.toLowerCase().contains(q) || item.name.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            children: [
              // Search Bar Pill matching Search_CameraScanner_Initial
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: 'Search stocks or ticker',
                    hintStyle: const TextStyle(color: Colors.black45, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Colors.black87),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, color: Colors.black54, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _focusNode.unfocus();
                            },
                          )
                        : IconButton(
                            icon: const Icon(Icons.crop_free, color: Colors.black87),
                            tooltip: 'Camera Scanner',
                            onPressed: () => context.push('/scanner'),
                          ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Search Dropdown Overlay matching Screen - Search by Name
              if (_query.isNotEmpty)
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return ListTile(
                        title: Text(
                          item.name,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                        subtitle: Text(
                          item.ticker,
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        onTap: () {
                          _focusNode.unfocus();
                          final pos = Position(
                            ticker: item.ticker,
                            companyName: item.name,
                            shares: 120,
                            currentPrice: item.price,
                            totalReturn: 3344.00,
                            dailyChangePercent: item.changePercent,
                            acquisitionDate: DateTime(2025, 11, 3),
                          );
                          context.push('/portfolio/ticker/${item.ticker}', extra: pos);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}