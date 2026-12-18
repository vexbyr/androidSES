import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../utils/constants.dart';
import 'api_service.dart';

class AuthResult {
  const AuthResult({required this.idToken, required this.email});

  final String idToken;
  final String email;
}

/// Вход по email и паролю через Firebase Auth REST API.
class AuthService {
  AuthService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? kFirebaseWebApiKey;

  final http.Client _client;
  final String _apiKey;

  bool get isConfigured => _apiKey.isNotEmpty;

  Future<AuthResult> signIn(String email, String password) async {
    if (!isConfigured) {
      throw const ApiException(
        'Вход не настроен: укажите kFirebaseWebApiKey в constants.dart.',
      );
    }
    final uri = Uri.https(
      'identitytoolkit.googleapis.com',
      '/v1/accounts:signInWithPassword',
      {'key': _apiKey},
    );
    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
              'returnSecureToken': true,
            }),
          )
          .timeout(kRequestTimeout);
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode != 200) {
        throw ApiException(_describe(_errorCode(data)));
      }
      final token = data is Map ? data['idToken'] as String? : null;
      if (token == null) {
        throw const ApiException('Сервер не вернул токен.');
      }
      return AuthResult(
        idToken: token,
        email: (data as Map)['email'] as String? ?? email,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Сервер не отвечает. Попробуйте ещё раз.');
    } catch (_) {
      throw const ApiException('Нет соединения с интернетом.');
    }
  }

  /// Firebase кладёт код ошибки в {"error": {"message": "..."}}.
  String? _errorCode(Object? data) {
    if (data is! Map) return null;
    final error = data['error'];
    return error is Map ? error['message']?.toString() : null;
  }

  String _describe(String? code) {
    final value = code ?? '';
    if (value.startsWith('EMAIL_NOT_FOUND') ||
        value.startsWith('INVALID_PASSWORD') ||
        value.startsWith('INVALID_LOGIN_CREDENTIALS')) {
      return 'Неверный email или пароль.';
    }
    if (value.startsWith('USER_DISABLED')) return 'Аккаунт отключён.';
    if (value.startsWith('TOO_MANY_ATTEMPTS')) {
      return 'Слишком много попыток. Попробуйте позже.';
    }
    return 'Не удалось войти. Попробуйте ещё раз.';
  }
}
