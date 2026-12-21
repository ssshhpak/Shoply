import 'price_offer.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final List<PriceOffer> offers;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.offers,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        category: json['category'] as String,
        imageUrl: json['imageUrl'] as String,
        offers: (json['offers'] as List<dynamic>).map((e) => PriceOffer.fromJson(e as Map<String, dynamic>)).toList(),
      );

  int get bestPrice => offers.map((e) => e.price).reduce((a, b) => a < b ? a : b);
  PriceOffer get bestOffer => offers.reduce((a, b) => a.price < b.price ? a : b);

  bool get hasRecentDrop {
    if (offers.isEmpty) return false;
    final history = bestOffer.history;
    if (history.length < 2) return false;
    return history.last.price < history.first.price;
  }
}
