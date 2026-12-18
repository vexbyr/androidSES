import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../utils/constants.dart';

/// Всё, что переживает перезапуск приложения: тема, корзина, избранное.
/// Любое чтение защищено: битые или отсутствующие данные дают значения по умолчанию.
class StorageService {
  StorageService(this._prefs);

  /// null, если SharedPreferences недоступны: тогда всё работает только в памяти.
  final SharedPreferences? _prefs;

  /// Не бросает исключений: при сбое prefs приложение стартует с пустым хранилищем.
  static Future<StorageService> create() async {
    try {
      return StorageService(await SharedPreferences.getInstance());
    } catch (_) {
      return StorageService(null);
    }
  }

  // --- тема ---
  bool get isDarkTheme => _prefs?.getBool(kPrefsTheme) ?? false;
  Future<void> saveDarkTheme(bool value) async {
    await _prefs?.setBool(kPrefsTheme, value);
  }

  // --- корзина ---
  List<CartItem> loadCart() {
    final raw = _prefs?.getString(kPrefsCart);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return _parseEach(list, CartItem.fromJson);
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCart(List<CartItem> items) async {
    await _prefs?.setString(
      kPrefsCart,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }

  // --- избранное ---
  List<String> loadFavoriteIds() {
    try {
      final raw = _prefs?.getString(kPrefsFavorites);
      if (raw == null) return [];
      return List<String>.from(jsonDecode(raw) as List<dynamic>);
    } catch (_) {
      // Битый JSON или старый формат (StringList): начинаем с пустого списка.
      return [];
    }
  }

  Future<void> saveFavoriteIds(List<String> ids) async {
    await _prefs?.setString(kPrefsFavorites, jsonEncode(ids));
  }

  // --- история заказов ---
  List<Order> loadOrders() {
    final raw = _prefs?.getString(kPrefsOrders);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return _parseEach(list, Order.fromJson);
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOrders(List<Order> orders) async {
    await _prefs?.setString(
      kPrefsOrders,
      jsonEncode(orders.map((o) => o.toJson()).toList()),
    );
  }

  /// Разбираем каждую запись отдельно: одна битая позиция не стирает остальные.
  static List<T> _parseEach<T>(
    List<dynamic> list,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final result = <T>[];
    for (final e in list) {
      try {
        result.add(fromJson(e as Map<String, dynamic>));
      } catch (_) {
        // пропускаем только эту запись
      }
    }
    return result;
  }
}
