import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../utils/constants.dart';

/// Ошибка сети или сервера с текстом, который можно показать пользователю.
class ApiException implements Exception {
  const ApiException(this.message, {this.offline = false});
  final String message;

  /// true — запрос не дошёл до сервера (нет сети). Экран ошибки
  /// показывает иконку Wi-Fi не по тексту, а по этому флагу.
  final bool offline;

  static const noInternet = ApiException(
    'Нет соединения с интернетом.',
    offline: true,
  );

  @override
  String toString() => message;
}

/// Единственное место, где приложение ходит в сеть: Firebase Realtime Database REST API.
class ApiService {
  ApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? kApiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  /// Все товары или только одной категории (индекс .indexOn: category в правилах БД).
  Future<List<Product>> fetchProducts({String? category}) async {
    final query = category == null
        ? null
        : {'orderBy': '"category"', 'equalTo': '"$category"'};
    final data = await _getJson(_uri('products', query));
    return _parseProducts(data);
  }

  /// Один товар или null, если такого id нет (Firebase отвечает null).
  Future<Product?> fetchProduct(String id) async {
    final data = await _getJson(_uri('products/$id'));
    if (data is! Map<String, dynamic>) return null;
    return Product.fromJson(data);
  }

  /// Категории в виде пар slug -> название.
  Future<Map<String, String>> fetchCategories() async {
    final data = await _getJson(_uri('categories'));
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

  /// Quote-символы в orderBy/equalTo обязательны; Uri.https сам их кодирует.
  Uri _uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(_baseUrl);
    return Uri.https(base.authority, '$path.json', query);
  }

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
      throw ApiException.noInternet;
    }
  }
}
