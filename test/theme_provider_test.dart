import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/providers/theme_provider.dart';
import 'package:narxoz_store/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('тема сохраняется и читается до создания провайдера', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    expect(storage.isDarkTheme, isFalse);

    final theme = ThemeProvider(isDark: storage.isDarkTheme, storage: storage);
    theme.setDark(true);
    await Future<void>.delayed(Duration.zero);
    expect(theme.mode, ThemeMode.dark);

    // «Перезапуск»: читаем сохранённое значение заново.
    final restored = StorageService(prefs);
    expect(restored.isDarkTheme, isTrue);
    expect(ThemeProvider(isDark: restored.isDarkTheme).mode, ThemeMode.dark);
  });
}
