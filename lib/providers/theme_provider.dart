import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  /// [isDark] читается из хранилища до runApp, поэтому первый кадр уже в нужной теме.
  ThemeProvider({required bool isDark, StorageService? storage}) {
    _isDark = isDark;
    _storage = storage;
  }

  StorageService? _storage;
  bool _isDark = false;

  bool get isDark => _isDark;
  ThemeMode get mode => _isDark ? ThemeMode.dark : ThemeMode.light;

  void setDark(bool value) {
    if (value == _isDark) return;
    _isDark = value;
    _storage?.saveDarkTheme(value).catchError((_) {});
    notifyListeners();
  }
}
