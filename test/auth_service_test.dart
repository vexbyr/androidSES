import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:narxoz_store/services/api_service.dart';
import 'package:narxoz_store/services/auth_service.dart';

void main() {
  test('успешный вход возвращает токен и шлёт returnSecureToken', () async {
    late http.Request sent;
    final auth = AuthService(
      apiKey: 'KEY',
      client: MockClient((req) async {
        sent = req;
        return http.Response(
          jsonEncode({'idToken': 'tok', 'email': 'a@b.kz'}),
          200,
        );
      }),
    );
    final result = await auth.signIn('a@b.kz', 'secret1');
    expect(result.idToken, 'tok');
    expect(sent.url.queryParameters['key'], 'KEY');
    expect(jsonDecode(sent.body)['returnSecureToken'], true);
  });

  test('неверный пароль -> понятное сообщение', () async {
    final auth = AuthService(
      apiKey: 'KEY',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'code': 400, 'message': 'INVALID_LOGIN_CREDENTIALS'},
          }),
          400,
        ),
      ),
    );
    await expectLater(
      auth.signIn('a@b.kz', 'bad'),
      throwsA(
        predicate((e) => e is ApiException && e.message.contains('Неверный')),
      ),
    );
  });

  test('без ключа вход сообщает о настройке', () async {
    final auth = AuthService(apiKey: '');
    expect(auth.isConfigured, isFalse);
    await expectLater(auth.signIn('a@b.kz', 'x'), throwsA(isA<ApiException>()));
  });
}
