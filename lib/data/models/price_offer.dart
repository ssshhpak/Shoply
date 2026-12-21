import 'price_point.dart';

class PriceOffer {
  final String storeId;
  final int price;
  final List<PricePoint> history;

  const PriceOffer({required this.storeId, required this.price, required this.history});

  factory PriceOffer.fromJson(Map<String, dynamic> json) => PriceOffer(
        storeId: json['storeId'] as String,
        price: json['price'] as int,
        history: (json['history'] as List<dynamic>).map((e) => PricePoint.fromJson(e as Map<String, dynamic>)).toList(),
      );
}
