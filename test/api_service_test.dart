import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:narxoz_store/services/api_service.dart';

const _base = 'https://demo-default-rtdb.firebasedatabase.app';

// Формат ответа Firebase: Map {id: объект}, а не список.
const _products = {
  'nx001': {
    'id': 'nx001',
    'title': 'Худи',
    'category': 'apparel',
    'price': 100,
  },
  'nx002': {
    'id': 'nx002',
    'title': 'Ручка',
    'category': 'stationery',
    'price': 50,
  },
};

http.Response _json(Object? body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

ApiService _api(MockClientHandler handler) =>
    ApiService(client: MockClient(handler), baseUrl: _base);

void main() {
  test('products.json: Map превращается в список', () async {
    late Uri requested;
    final api = _api((req) async {
      requested = req.url;
      return _json(_products);
    });
    final list = await api.fetchProducts();
    expect(requested.host, 'demo-default-rtdb.firebasedatabase.app');
    expect(requested.path, '/products.json');
    expect(list.map((p) => p.id), ['nx001', 'nx002']);
    expect(list.first.price, 100.0);
  });

  test('null в ответе (пустая база) -> пустой список', () async {
    final api = _api((_) async => http.Response('null', 200));
    expect(await api.fetchProducts(), isEmpty);
  });

  test('фильтр: orderBy и equalTo с кавычками', () async {
    late Uri requested;
    final api = _api((req) async {
      requested = req.url;
      return _json({'nx002': _products['nx002']});
    });
    final list = await api.fetchProducts(category: 'stationery');
    expect(requested.path, '/products.json');
    expect(requested.queryParameters['orderBy'], '"category"');
    expect(requested.queryParameters['equalTo'], '"stationery"');
    expect(list.single.id, 'nx002');
  });

  test('products/{id}.json: товар найден', () async {
    late Uri requested;
    final api = _api((req) async {
      requested = req.url;
      return _json(_products['nx001']);
    });
    expect((await api.fetchProduct('nx001'))?.title, 'Худи');
    expect(requested.path, '/products/nx001.json');
  });

  test('products/{id}.json: null -> товар не найден', () async {
    final api = _api((_) async => http.Response('null', 200));
    expect(await api.fetchProduct('nope'), isNull);
  });

  test('categories.json', () async {
    final api = _api(
      (_) async => _json({
        'apparel': {'slug': 'apparel', 'name': 'Одежда'},
      }),
    );
    expect(await api.fetchCategories(), {'apparel': 'Одежда'});
  });

  test('ошибка сервера -> ApiException, но не «нет сети»', () async {
    final api = _api((_) async => http.Response('boom', 500));
    await expectLater(
      api.fetchProducts(),
      throwsA(predicate((e) => e is ApiException && !e.offline)),
    );
  });

  test('сетевая ошибка -> понятное сообщение', () async {
    final api = _api((_) async => throw http.ClientException('offline'));
    await expectLater(
      api.fetchProducts(),
      throwsA(
        predicate(
          (e) =>
              e is ApiException &&
              e.offline &&
              e.message == 'Нет соединения с интернетом.',
        ),
      ),
    );
  });
}
