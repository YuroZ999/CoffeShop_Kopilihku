import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_session.dart';
import '../services/local_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  UserSession? _session;

  AuthProvider(this._storage) {
    _session = _storage.getSession();
  }

  UserSession? get session => _session;
  bool get isLoggedIn => _session != null;

  Future<void> login({required String username, required String email}) async {
    _session = UserSession(
      username: username.trim(),
      email: email.trim(),
      savedAt: DateTime.now(),
    );
    await _storage.saveSession(_session!);
    notifyListeners();
  }

  Future<void> logout() async {
    _session = null;
    await _storage.clearSession();
    notifyListeners();
  }
}

class ThemeProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  ThemeMode _mode;

  ThemeProvider(this._storage) : _mode = _storage.getThemeMode();

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    await _storage.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> toggleDark(bool value) =>
      setMode(value ? ThemeMode.dark : ThemeMode.light);
}

class FavoriteProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final List<Product> _items;
  final List<int> _ids;

  FavoriteProvider(this._storage)
      : _items = _storage.getFavorites(),
        _ids = _storage.getFavorites().map((e) => e.id).toList();

  List<Product> get items => List.unmodifiable(_items);
  int get count => _items.length;

  bool isFavorite(int id) => _ids.contains(id);

  Future<void> toggle(Product product) async {
    final index = _items.indexWhere((e) => e.id == product.id);
    if (index >= 0) {
      _items.removeAt(index);
      _ids.remove(product.id);
    } else {
      _items.insert(0, product);
      _ids.add(product.id);
    }
    await _storage.saveFavorites(_items);
    notifyListeners();
  }

  Future<void> remove(int id) async {
    _items.removeWhere((e) => e.id == id);
    _ids.remove(id);
    await _storage.saveFavorites(_items);
    notifyListeners();
  }

  Future<void> clear() async {
    _items.clear();
    _ids.clear();
    await _storage.saveFavorites(_items);
    notifyListeners();
  }
}

class CartProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final List<CartItem> _items;

  CartProvider(this._storage) : _items = _storage.getCart();

  List<CartItem> get items => List.unmodifiable(_items);
  int get totalQty => _items.fold(0, (sum, e) => sum + e.qty);
  int get subtotal => _items.fold(0, (sum, e) => sum + e.lineTotal);
  bool get isEmpty => _items.isEmpty;

  Future<void> add(CartItem item) async {
    final index = _items.indexWhere((e) => e.mergeKey == item.mergeKey);
    if (index >= 0) {
      final current = _items[index];
      _items[index] =
          current.copyWith(qty: (current.qty + item.qty).clamp(1, 20));
    } else {
      _items.add(item);
    }
    await _storage.saveCart(_items);
    notifyListeners();
  }

  Future<void> updateQty(int index, int qty) async {
    if (index < 0 || index >= _items.length) return;
    _items[index] = _items[index].copyWith(qty: qty.clamp(1, 20));
    await _storage.saveCart(_items);
    notifyListeners();
  }

  Future<void> removeAt(int index) async {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    await _storage.saveCart(_items);
    notifyListeners();
  }

  Future<void> clear() async {
    _items.clear();
    await _storage.saveCart(_items);
    notifyListeners();
  }
}

class OrderProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final List<Order> _orders;

  OrderProvider(this._storage) : _orders = _storage.getOrders();

  List<Order> get orders => List.unmodifiable(_orders);
  int get count => _orders.length;

  Future<Order> createOrder({
    required List<CartItem> items,
    required int subtotal,
    required int deliveryFee,
    required String method,
    required String note,
    required String customerName,
    required String phone,
    required String address,
    required String paymentMethod,
  }) async {
    final now = DateTime.now();
    final date =
        '${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final time =
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';

    final order = Order(
      id: now.millisecondsSinceEpoch.toString(),
      code: 'KPL-$date-$time',
      createdAt: now,
      items: List<CartItem>.from(items),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: subtotal + deliveryFee,
      method: method,
      note: note,
      customerName: customerName,
      phone: phone,
      address: address,
      paymentMethod: paymentMethod,
      status: 'Diproses',
    );

    _orders.insert(0, order);
    await _storage.saveOrders(_orders);
    notifyListeners();
    return order;
  }

  Future<void> clear() async {
    _orders.clear();
    await _storage.saveOrders(_orders);
    notifyListeners();
  }
}
