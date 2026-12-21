class PricePoint {
  final DateTime date;
  final int price;

  const PricePoint({required this.date, required this.price});

  factory PricePoint.fromJson(Map<String, dynamic> json) =>
      PricePoint(date: DateTime.parse(json['date'] as String), price: json['price'] as int);

  Map<String, dynamic> toJson() => {'date': date.toIso8601String().substring(0, 10), 'price': price};
}
