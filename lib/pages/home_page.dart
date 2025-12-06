import 'dart:async';
import 'package:flutter/material.dart';
import '../services/crypto_service.dart';
import '../models/crypto.dart';
import 'coin_page.dart';

class HomePage extends StatefulWidget {
  final bool isDark;
  final VoidCallback onThemeChanged;

  const HomePage({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Crypto> coins = [];
  List<Crypto> filtered = [];
  bool isLoading = true;

  Timer? autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    fetchData();

    // 🔄 AUTO REFRESH EVERY 10 SECONDS
    autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      // don't await here — fire-and-forget is OK
      fetchData();
    });
  }

  @override
  void dispose() {
    autoRefreshTimer?.cancel(); // ⛔ Stop timer when page closes
    super.dispose();
  }

  // <-- CHANGED: return Future<void> so it can be awaited by RefreshIndicator
  Future<void> fetchData() async {
    final data = await CryptoService.fetchCryptos();

    if (!mounted) return;

    setState(() {
      coins = data;

      filtered = filtered.isEmpty
          ? data
          : data
              .where((coin) =>
                  coin.name.toLowerCase().contains(_currentQuery.toLowerCase()))
              .toList();

      isLoading = false;
    });
  }

  String _currentQuery = "";

  void searchCoin(String query) {
    _currentQuery = query;

    final results = coins.where((coin) {
      final q = query.toLowerCase();
      return coin.name.toLowerCase().contains(q) ||
          coin.symbol.toLowerCase().contains(q);
    }).toList();

    setState(() => filtered = results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Crypto Price Tracker"),
        actions: [
          IconButton(
            icon: widget.isDark
                ? const Icon(Icons.light_mode)
                : const Icon(Icons.dark_mode),
            onPressed: widget.onThemeChanged,
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // SEARCH BAR
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    onChanged: searchCoin,
                    decoration: InputDecoration(
                      hintText: "Search coin...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await fetchData(); // 🔄 now valid because fetchData returns Future<void>
                    },
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final coin = filtered[i];
                        return ListTile(
                          leading: Image.network(coin.image, width: 40),
                          title: Text(coin.name),
                          subtitle: Text(coin.symbol.toUpperCase()),
                          trailing: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("\$${coin.price.toStringAsFixed(2)}"),
                              Text(
                                "${coin.change.toStringAsFixed(2)}%",
                                style: TextStyle(
                                  color: coin.change >= 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CoinPage(coin: coin),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}