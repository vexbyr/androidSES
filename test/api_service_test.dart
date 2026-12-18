import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:narxoz_store/services/api_service.dart';

void main() {
  const db = {
    'products': {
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
    },
    'categories': {
      'apparel': {'slug': 'apparel', 'name': 'Одежда'},
    },
  };

  ApiService fallbackService(MockClientHandler handler) => ApiService(
    client: MockClient(handler),
    baseUrl: '',
    fallbackUrl: 'https://x.test/db.json',
  );

  test('парсит Map товаров из общего JSON', () async {
    final api = fallbackService(
      (_) async => http.Response.bytes(utf8.encode(jsonEncode(db)), 200),
    );
    final list = await api.fetchProducts();
    expect(list.length, 2);
    expect(list.first.title, 'Худи');
  });

  test('фильтр по категории', () async {
    final api = fallbackService(
      (_) async => http.Response.bytes(utf8.encode(jsonEncode(db)), 200),
    );
    final list = await api.fetchProducts(category: 'stationery');
    expect(list.map((p) => p.id), ['nx002']);
  });

  test('товар не найден -> null', () async {
    final api = fallbackService(
      (_) async => http.Response.bytes(utf8.encode(jsonEncode(db)), 200),
    );
    expect(await api.fetchProduct('nope'), isNull);
    expect((await api.fetchProduct('nx001'))?.id, 'nx001');
  });

  test('null в ответе Firebase -> пустой список', () async {
    final api = ApiService(
      client: MockClient((_) async => http.Response('null', 200)),
      baseUrl: 'https://demo-default-rtdb.firebasedatabase.app',
    );
    expect(await api.fetchProducts(), isEmpty);
  });

  test('Firebase: запрос по категории содержит orderBy и equalTo', () async {
    late Uri requested;
    final api = ApiService(
      client: MockClient((req) async {
        requested = req.url;
        return http.Response('{}', 200);
      }),
      baseUrl: 'https://demo-default-rtdb.firebasedatabase.app',
    );
    await api.fetchProducts(category: 'apparel');
    expect(requested.path, '/products.json');
    expect(requested.queryParameters['orderBy'], '"category"');
    expect(requested.queryParameters['equalTo'], '"apparel"');
  });

  test('ошибка сервера превращается в ApiException', () async {
    final api = fallbackService((_) async => http.Response('boom', 500));
    expect(api.fetchProducts(), throwsA(isA<ApiException>()));
  });

  test('сетевая ошибка превращается в понятное сообщение', () async {
    final api = fallbackService(
      (_) async => throw http.ClientException('offline'),
    );
    await expectLater(
      api.fetchProducts(),
      throwsA(
        predicate((e) => e is ApiException && e.message.contains('интернет')),
      ),
    );
  });

  test('категории', () async {
    final api = fallbackService(
      (_) async => http.Response.bytes(utf8.encode(jsonEncode(db)), 200),
    );
    expect(await api.fetchCategories(), {'apparel': 'Одежда'});
  });
}
