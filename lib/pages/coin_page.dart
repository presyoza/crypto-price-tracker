import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/crypto.dart';
import '../services/chart_service.dart';

class CoinPage extends StatefulWidget {
  final Crypto coin;

  const CoinPage({super.key, required this.coin});

  @override
  State<CoinPage> createState() => _CoinPageState();
}

class _CoinPageState extends State<CoinPage> {
  List<ChartPoint> chartData = [];
  bool loading = true;

  String selectedRange = "1";

  @override
  void initState() {
    super.initState();
    loadChart("1");
  }

  Future<void> loadChart(String days) async {
    setState(() {
      loading = true;
      selectedRange = days;
    });

    final data = await ChartService.fetchChart(widget.coin.id, days: days);

    setState(() {
      chartData = data;
      loading = false;
    });
  }

  Widget rangeButton(String label, String value) {
    final isSelected = selectedRange == value;

    return GestureDetector(
      onTap: () => loadChart(value),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.coin.name)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Image.network(widget.coin.image, height: 70),
                  const SizedBox(height: 10),

                  Text(
                    "\$${widget.coin.price.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      rangeButton("1D", "1"),
                      rangeButton("7D", "7"),
                      rangeButton("30D", "30"),
                      rangeButton("1Y", "365"),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: LineChart(
                      LineChartData(
                        borderData: FlBorderData(show: false),

                        // ---- FIXED TITLES ----
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval:
                                  (chartData.length / 5).floorToDouble(),
                              getTitlesWidget: (value, meta) {
                                int idx = value.toInt();
                                if (idx < 0 || idx >= chartData.length) {
                                  return const SizedBox();
                                }
                                return Text(
                                  DateFormat("MMM d")
                                      .format(chartData[idx].day),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),

                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                            spots: List.generate(
                              chartData.length,
                              (i) => FlSpot(
                                i.toDouble(),
                                chartData[i].price,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
