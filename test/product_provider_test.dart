import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:narxoz_store/providers/load_state.dart';
import 'package:narxoz_store/providers/product_provider.dart';
import 'package:narxoz_store/services/api_service.dart';

const _db = {
  'products': {
    'a': {
      'id': 'a',
      'title': 'Худи красное',
      'description': 'тёплое',
      'category': 'apparel',
      'price': 100,
    },
    'b': {
      'id': 'b',
      'title': 'Ручка',
      'description': 'синяя ХУДИ-стиль',
      'category': 'stationery',
      'price': 10,
    },
    'c': {
      'id': 'c',
      'title': 'Кружка',
      'description': 'керамика',
      'category': 'accessories',
      'price': 30,
    },
  },
  'categories': {
    'apparel': {'slug': 'apparel', 'name': 'Одежда'},
    'stationery': {'slug': 'stationery', 'name': 'Канцелярия'},
  },
};

ProductProvider _provider({bool fail = false}) {
  final client = MockClient((req) async {
    if (fail) throw http.ClientException('offline');
    final body = req.url.path == '/categories.json'
        ? _db['categories']
        : _db['products'];
    return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
  });
  return ProductProvider(
    ApiService(
      client: client,
      baseUrl: 'https://x-default-rtdb.firebasedatabase.app',
    ),
  );
}

void main() {
  test('успешная загрузка: loading -> success', () async {
    final p = _provider();
    expect(p.state, LoadState.idle);
    final future = p.loadProducts();
    expect(p.state, LoadState.loading);
    await future;
    expect(p.state, LoadState.success);
    expect(p.products.length, 3);
  });

  test('ошибка сети -> error с понятным текстом', () async {
    final p = _provider(fail: true);
    await p.loadProducts();
    expect(p.state, LoadState.error);
    expect(p.error, 'Нет соединения с интернетом.');
    expect(p.isOffline, isTrue);
  });

  test('поиск без учёта регистра по title и description', () async {
    final p = _provider();
    await p.loadProducts();
    p.setQuery('ХУДИ');
    expect(p.filteredProducts.map((e) => e.id), ['a', 'b']);
    p.setQuery('кружка');
    expect(p.filteredProducts.map((e) => e.id), ['c']);
  });

  test('фильтр по категории и сброс', () async {
    final p = _provider();
    await p.loadProducts();
    p.selectCategory('stationery');
    expect(p.filteredProducts.map((e) => e.id), ['b']);
    p.selectCategory(null);
    expect(p.filteredProducts.length, 3);
    expect(p.categories['apparel'], 'Одежда');
  });
}
