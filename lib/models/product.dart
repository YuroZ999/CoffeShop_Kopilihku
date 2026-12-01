import '../core/utils/pricing.dart';

class Product {
  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> ingredients;
  final String category; // Hot, Cold, Others
  final int basePrice;
  final double rating;
  final List<String> moodTags;
  final bool isBestSeller;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.ingredients,
    required this.category,
    required this.basePrice,
    required this.rating,
    required this.moodTags,
    required this.isBestSeller,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt() ?? 0;
    return Product(
      id: id,
      name: json['name'] as String? ?? 'Menu Kopi',
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      ingredients: (json['ingredients'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      category: json['category'] as String? ?? 'Others',
      basePrice: (json['basePrice'] as num?)?.toInt() ?? basePriceFor(id),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      moodTags: (json['moodTags'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isBestSeller: json['isBestSeller'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'imageUrl': imageUrl,
        'ingredients': ingredients,
        'category': category,
        'basePrice': basePrice,
        'rating': rating,
        'moodTags': moodTags,
        'isBestSeller': isBestSeller,
      };
}
