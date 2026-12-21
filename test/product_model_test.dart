import 'package:flutter_test/flutter_test.dart';
import 'package:price_compare/data/models/product.dart';
import 'package:price_compare/data/models/price_offer.dart';
import 'package:price_compare/data/models/price_point.dart';

void main() {
  test('best price is calculated correctly', () {
    final product = Product(
      id: 'test',
      name: 'Тестовый товар',
      description: 'Описание',
      category: 'Продукты',
      imageUrl: '',
      offers: [
        PriceOffer(storeId: 'a', price: 900, history: [PricePoint(date: DateTime(2026, 1, 1), price: 900)]),
        PriceOffer(storeId: 'b', price: 850, history: [PricePoint(date: DateTime(2026, 1, 1), price: 850)]),
      ],
    );
    expect(product.bestPrice, 850);
  });
}
