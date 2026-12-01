import 'cart_item.dart';

class Order {
  final String id;
  final String code;
  final DateTime createdAt;
  final List<CartItem> items;
  final int subtotal;
  final int deliveryFee;
  final int total;
  final String method; // Pickup / Delivery
  final String note;
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  final String status;

  const Order({
    required this.id,
    required this.code,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.method,
    required this.note,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.status,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.qty);

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ??
                DateTime.now(),
        items: (json['items'] as List?)
                ?.map((e) => CartItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
        deliveryFee: (json['deliveryFee'] as num?)?.toInt() ?? 0,
        total: (json['total'] as num?)?.toInt() ?? 0,
        method: json['method'] as String? ?? 'Pickup',
        note: json['note'] as String? ?? '',
        customerName: json['customerName'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
        paymentMethod: json['paymentMethod'] as String? ?? 'Cash',
        status: json['status'] as String? ?? 'Diproses',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'createdAt': createdAt.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'method': method,
        'note': note,
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'paymentMethod': paymentMethod,
        'status': status,
      };
}
