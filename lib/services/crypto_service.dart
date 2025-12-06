import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/crypto.dart';

class CryptoService {
  static const String apiKey = "YOUR_API_KEY_HERE";

  static Future<List<Crypto>> fetchCryptos() async {
    final url = Uri.parse(
      "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd",
    );

    final response = await http.get(
      url,
      headers: {
        "x-cg-api-key": apiKey,
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data
          .map((e) => Crypto.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      print("Error: ${response.statusCode}");
      print(response.body);
      throw Exception("Failed to load crypto data");
    }
  }
}