import 'dart:convert';
import 'package:http/http.dart' as http;

class ChartPoint {
  final DateTime day;
  final double price;

  ChartPoint(this.day, this.price);
}

class ChartService {
  static Future<List<ChartPoint>> fetchChart(String id, {String days = "7"}) async {
    final url = Uri.parse(
      "https://api.coingecko.com/api/v3/coins/$id/market_chart?vs_currency=usd&days=$days",
    );

    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception("Failed to load chart");
    }

    final data = jsonDecode(res.body);
    final List prices = data["prices"];

    return prices.map((e) {
      final time = DateTime.fromMillisecondsSinceEpoch(e[0]);
      final price = (e[1] as num).toDouble();
      return ChartPoint(time, price);
    }).toList();
  }
}