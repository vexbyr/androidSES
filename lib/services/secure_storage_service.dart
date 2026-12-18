import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Токен Firebase Auth хранится в зашифрованном хранилище (Keystore на Android),
/// а не в SharedPreferences, где его мог бы прочитать любой с доступом к файлу.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'id_token';
  static const String _emailKey = 'user_email';

  Future<void> saveSession({
    required String token,
    required String email,
  }) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
      await _storage.write(key: _emailKey, value: email);
    } catch (_) {
      // Хранилище недоступно: сессия просто не переживёт перезапуск.
    }
  }

  Future<String?> readToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<String?> readEmail() async {
    try {
      return await _storage.read(key: _emailKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _emailKey);
    } catch (_) {}
  }
}
