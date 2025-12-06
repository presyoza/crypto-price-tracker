class Crypto {
  final String id;
  final String name;
  final String symbol;
  final double price;
  final double change;
  final String image;

  double? oldPrice; // 👈 ADDED FOR PRICE ANIMATION

  Crypto({
    required this.id,
    required this.name,
    required this.symbol,
    required this.price,
    required this.change,
    required this.image,
    this.oldPrice, // 👈 INCLUDED IN CONSTRUCTOR
  });

  factory Crypto.fromJson(Map<String, dynamic> json) {
    return Crypto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      price: (json['current_price'] as num?)?.toDouble() ?? 0.0,
      change:
          (json['price_change_percentage_24h'] as num?)?.toDouble() ?? 0.0,
      image: json['image'] as String? ?? '',
    );
  }
}