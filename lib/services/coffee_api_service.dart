import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_config.dart';
import '../core/utils/pricing.dart';
import '../models/product.dart';

class CoffeeApiService {
  final http.Client _client;

  CoffeeApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Product>> fetchMenu() async {
    final results = await Future.wait(
      ApiConfig.menuIds.map(_fetchOne),
    );

    final products = results.whereType<Product>().toList();
    if (products.isEmpty) {
      throw const ApiException('Menu tidak dapat dimuat. Periksa koneksimu.');
    }

    // Pertahankan urutan menu kurasi.
    products.sort(
      (a, b) => ApiConfig.menuIds
          .indexOf(a.id.toString())
          .compareTo(ApiConfig.menuIds.indexOf(b.id.toString())),
    );
    return products;
  }

  Future<Product?> _fetchOne(String id) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/lookup.php?i=$id');
      final response = await _client.get(uri).timeout(ApiConfig.timeout);

      if (response.statusCode != 200) return null;

      final body = jsonDecode(response.body);
      final drinks = body is Map<String, dynamic> ? body['drinks'] : null;
      if (drinks is! List || drinks.isEmpty) return null;

      final drink = drinks.first;
      if (drink is! Map<String, dynamic>) return null;

      // Jaga-jaga: jangan tampilkan minuman beralkohol.
      final alcoholic = (drink['strAlcoholic'] as String? ?? '').toLowerCase();
      if (alcoholic.contains('alcoholic') && !alcoholic.contains('non')) {
        return null;
      }

      final ingredients = <String>[];
      for (var i = 1; i <= 15; i++) {
        final value = drink['strIngredient$i'];
        if (value is String && value.trim().isNotEmpty) {
          ingredients.add(value.trim());
        }
      }

      final instructions =
          (drink['strInstructions'] as String? ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
      final description = instructions.length > 190
          ? '${instructions.substring(0, 190)}...'
          : instructions;

      return Product(
        id: int.tryParse(id) ?? 0,
        name: drink['strDrink'] as String? ?? 'Menu Kopi',
        description: description.isEmpty
            ? 'Minuman pilihan barista Kopilihku.'
            : description,
        imageUrl: drink['strDrinkThumb'] as String? ?? '',
        ingredients: ingredients,
        category: ApiConfig.categoryById[id] ?? 'Others',
        basePrice: basePriceFor(int.tryParse(id) ?? 0),
        rating: ratingFor(int.tryParse(id) ?? 0),
        moodTags: ApiConfig.moodById[id] ?? const ['Santai'],
        isBestSeller: ApiConfig.bestSellerIds.contains(id),
      );
    } catch (_) {
      return null;
    }
  }
}
