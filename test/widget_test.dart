import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_coffeshop_oman/core/utils/pricing.dart';
import 'package:flutter_coffeshop_oman/models/product.dart';

void main() {
  test('harga deterministik dan format rupiah', () {
    expect(basePriceFor(12770), 22000);
    expect(formatRupiah(22000), contains('22.000'));
  });

  test('Product JSON roundtrip', () {
    const product = Product(
      id: 1,
      name: 'Iced Coffee',
      description: 'Enak',
      imageUrl: '',
      ingredients: ['Coffee'],
      category: 'Cold',
      basePrice: 22000,
      rating: 4.8,
      moodTags: ['Segar'],
      isBestSeller: true,
    );

    final restored = Product.fromJson(product.toJson());
    expect(restored.name, product.name);
    expect(restored.basePrice, product.basePrice);
    expect(restored.ingredients, product.ingredients);
  });
}
