import 'package:flutter/foundation.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._auth, this._secure);

  final AuthService _auth;
  final SecureStorageService _secure;

  String? _email;
  bool _loading = false;
  String _error = '';

  bool get isLoggedIn => _email != null;
  String? get email => _email;
  bool get isLoading => _loading;
  String get error => _error;
  bool get isConfigured => _auth.isConfigured;

  /// Вызывается при старте: если токен есть в защищённом хранилище, сессия восстановлена.
  Future<void> restore() async {
    try {
      final token = await _secure.readToken();
      if (token != null && token.isNotEmpty) {
        _email = await _secure.readEmail() ?? 'Пользователь';
        notifyListeners();
      }
    } catch (_) {
      // Сессию восстановить не удалось: остаёмся гостем.
    }
  }

  Future<bool> signIn(String email, String password) async {
    _loading = true;
    _error = '';
    notifyListeners();
    try {
      final result = await _auth.signIn(email, password);
      await _secure.saveSession(token: result.idToken, email: result.email);
      _email = result.email;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Не удалось войти. Попробуйте ещё раз.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _secure.clear();
    _email = null;
    notifyListeners();
  }
}
