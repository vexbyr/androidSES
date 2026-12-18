import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../utils/constants.dart';

/// Ошибка сети или сервера с текстом, который можно показать пользователю.
class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Единственное место, где приложение ходит в сеть.
/// Если [kApiBaseUrl] пуст, данные берутся из JSON в репозитории
/// (структура та же, что у Firebase: products и categories).
class ApiService {
  ApiService({http.Client? client, String? baseUrl, String? fallbackUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? kApiBaseUrl,
      _fallbackUrl = fallbackUrl ?? kFallbackDbUrl;

  final http.Client _client;
  final String _baseUrl;
  final String _fallbackUrl;

  bool get _useFirebase => _baseUrl.isNotEmpty;

  /// Все товары (или только одной категории).
  Future<List<Product>> fetchProducts({String? category}) async {
    final Object? data;
    if (_useFirebase) {
      final query = category == null
          ? null
          : {'orderBy': '"category"', 'equalTo': '"$category"'};
      data = await _getJson(_firebaseUri('products', query));
    } else {
      final db = await _getJson(Uri.parse(_fallbackUrl));
      data = _section(db, 'products');
    }
    final products = _parseProducts(data);
    if (!_useFirebase && category != null) {
      return products.where((p) => p.category == category).toList();
    }
    return products;
  }

  /// Один товар или null, если такого id нет.
  Future<Product?> fetchProduct(String id) async {
    final Object? data;
    if (_useFirebase) {
      data = await _getJson(_firebaseUri('products/$id'));
    } else {
      final db = await _getJson(Uri.parse(_fallbackUrl));
      final products = _section(db, 'products');
      data = products is Map ? products[id] : null;
    }
    if (data is! Map<String, dynamic>) return null;
    return Product.fromJson(data);
  }

  /// Категории в виде пар slug -> название.
  Future<Map<String, String>> fetchCategories() async {
    final Object? data;
    if (_useFirebase) {
      data = await _getJson(_firebaseUri('categories'));
    } else {
      final db = await _getJson(Uri.parse(_fallbackUrl));
      data = _section(db, 'categories');
    }
    if (data is! Map) return {};
    final result = <String, String>{};
    for (final entry in data.values) {
      if (entry is Map) {
        final slug = entry['slug']?.toString();
        if (slug != null) result[slug] = entry['name']?.toString() ?? slug;
      }
    }
    return result;
  }

  Uri _firebaseUri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(_baseUrl);
    return Uri.https(base.authority, '$path.json', query);
  }

  Object? _section(Object? db, String name) => db is Map ? db[name] : null;

  /// Firebase отдаёт Map {id: товар}, а не список. null означает пустую базу.
  List<Product> _parseProducts(Object? data) {
    if (data is Map) {
      return data.values
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
    }
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
    }
    return [];
  }

  Future<Object?> _getJson(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(kRequestTimeout);
      if (response.statusCode != 200) {
        throw ApiException('Сервер вернул ошибку ${response.statusCode}');
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Сервер не отвечает. Попробуйте ещё раз.');
    } on FormatException {
      throw const ApiException('Не удалось разобрать ответ сервера.');
    } catch (_) {
      // SocketException, ClientException и т.п.
      throw const ApiException('Нет соединения с интернетом.');
    }
  }
}
