import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/product.dart';
import '../services/coffee_api_service.dart';
import '../services/local_storage_service.dart';

enum MenuStatus { initial, loading, success, error }

class MenuProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final CoffeeApiService _api;

  MenuProvider(this._storage, this._api) {
    _products = _storage.getCachedMenu();
    if (_products.isNotEmpty) {
      _isFromCache = true;
      _status = MenuStatus.success;
    }
  }

  List<Product> _products = [];
  MenuStatus _status = MenuStatus.initial;
  String? _error;
  bool _isFromCache = false;
  bool _isOffline = false;

  List<Product> get products => List.unmodifiable(_products);
  MenuStatus get status => _status;
  String? get error => _error;
  bool get isFromCache => _isFromCache;
  bool get isOffline => _isOffline;
  bool get hasProducts => _products.isNotEmpty;
  DateTime? get cachedAt => _storage.getCacheTime();

  List<String> get categories => const ['Hot', 'Cold', 'Others'];

  List<String> get moods {
    final set = <String>{};
    for (final p in _products) {
      set.addAll(p.moodTags);
    }
    return set.toList()..sort();
  }

  Future<void> loadMenu() async {
    _status = MenuStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final fresh = await _api.fetchMenu();
      _products = fresh;
      _isFromCache = false;
      _isOffline = false;
      await _storage.saveMenuCache(fresh);
      _status = MenuStatus.success;
    } catch (e) {
      _error = e.toString();
      _status = _products.isEmpty ? MenuStatus.error : MenuStatus.success;
    }
    notifyListeners();
  }

  Future<void> useOfflineMenu() async {
    try {
      final raw = await rootBundle.loadString('assets/data/fallback_menu.json');
      final list = jsonDecode(raw) as List;
      _products =
          list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      _isFromCache = false;
      _isOffline = true;
      _error = null;
      _status = MenuStatus.success;
      await _storage.saveMenuCache(_products);
    } catch (_) {
      _error = 'Menu offline tidak tersedia.';
      _status = MenuStatus.error;
    }
    notifyListeners();
  }

  Future<void> clearCache() async {
    _products = [];
    _isFromCache = false;
    _isOffline = false;
    _status = MenuStatus.initial;
    notifyListeners();
  }
}
