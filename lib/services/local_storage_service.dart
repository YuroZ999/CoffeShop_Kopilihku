import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_session.dart';

class LocalStorageService {
  final SharedPreferences prefs;

  LocalStorageService(this.prefs);

  static const _kVersion = 'kopilihku_storage_version';
  static const _kSession = 'kopilihku_session';
  static const _kFavorites = 'kopilihku_favorites';
  static const _kCart = 'kopilihku_cart';
  static const _kOrders = 'kopilihku_orders';
  static const _kMenuCache = 'kopilihku_menu_cache';
  static const _kTheme = 'kopilihku_theme';
  static const _kOnboarded = 'kopilihku_onboarded';

  static const List<String> _allKeys = [
    _kVersion,
    _kSession,
    _kFavorites,
    _kCart,
    _kOrders,
    _kMenuCache,
    _kTheme,
    _kOnboarded,
  ];

  Future<void> init() async {
    if (!prefs.containsKey(_kVersion)) {
      await prefs.setInt(_kVersion, 1);
    }
  }

  // ---------------------- SESSION ----------------------
  UserSession? getSession() {
    final raw = prefs.getString(_kSession);
    if (raw == null) return null;
    try {
      return UserSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession(UserSession session) async {
    await prefs.setString(_kSession, jsonEncode(session.toJson()));
  }

  Future<void> clearSession() async {
    await prefs.remove(_kSession);
  }

  // ---------------------- FAVORITES ----------------------
  List<Product> getFavorites() {
    final raw = prefs.getString(_kFavorites);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFavorites(List<Product> items) async {
    await prefs.setString(
      _kFavorites,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  // ---------------------- CART ----------------------
  List<CartItem> getCart() {
    final raw = prefs.getString(_kCart);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCart(List<CartItem> items) async {
    await prefs.setString(
      _kCart,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  // ---------------------- ORDERS ----------------------
  List<Order> getOrders() {
    final raw = prefs.getString(_kOrders);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOrders(List<Order> orders) async {
    final trimmed = orders.take(30).toList();
    await prefs.setString(
      _kOrders,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  // ---------------------- MENU CACHE ----------------------
  List<Product> getCachedMenu() {
    final raw = prefs.getString(_kMenuCache);
    if (raw == null) return [];
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final products = map['products'] as List? ?? [];
      return products
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  DateTime? getCacheTime() {
    final raw = prefs.getString(_kMenuCache);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return DateTime.tryParse(map['savedAt'] as String? ?? '');
    } catch (_) {
      return null;
    }
  }

  Future<void> saveMenuCache(List<Product> items) async {
    await prefs.setString(
      _kMenuCache,
      jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'products': items.map((e) => e.toJson()).toList(),
      }),
    );
  }

  // ---------------------- THEME ----------------------
  ThemeMode getThemeMode() {
    final value = prefs.getString(_kTheme) ?? 'light';
    return switch (value) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await prefs.setString(_kTheme, value);
  }

  Future<void> setOnboarded() async {
    await prefs.setBool(_kOnboarded, true);
  }

  bool get isOnboarded => prefs.getBool(_kOnboarded) ?? false;

  Future<void> clearAll() async {
    for (final key in _allKeys) {
      await prefs.remove(key);
    }
  }
}
