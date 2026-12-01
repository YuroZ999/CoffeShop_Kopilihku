import 'product.dart';

class CartItem {
  final Product product;
  final String size;
  final String sugar;
  final String ice;
  final int qty;
  final String note;
  final int unitPrice;

  const CartItem({
    required this.product,
    required this.size,
    required this.sugar,
    required this.ice,
    required this.qty,
    required this.note,
    required this.unitPrice,
  });

  int get lineTotal => unitPrice * qty;

  String get optionSummary => '$size • $sugar • $ice';

  String get mergeKey => '${product.id}|$size|$sugar|$ice|$note';

  CartItem copyWith({int? qty, String? note}) => CartItem(
        product: product,
        size: size,
        sugar: sugar,
        ice: ice,
        qty: qty ?? this.qty,
        note: note ?? this.note,
        unitPrice: unitPrice,
      );

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: Product.fromJson(json['product'] as Map<String, dynamic>),
        size: json['size'] as String? ?? 'M',
        sugar: json['sugar'] as String? ?? 'Normal',
        ice: json['ice'] as String? ?? 'Normal',
        qty: (json['qty'] as num?)?.toInt() ?? 1,
        note: json['note'] as String? ?? '',
        unitPrice: (json['unitPrice'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'size': size,
        'sugar': sugar,
        'ice': ice,
        'qty': qty,
        'note': note,
        'unitPrice': unitPrice,
      };
}
