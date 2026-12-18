import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/load_state.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Хранилище читаем до runApp: корзина и тема готовы к первому кадру.
  StorageService storage;
  try {
    storage = await StorageService.create().timeout(const Duration(seconds: 3));
  } catch (_) {
    storage = StorageService(null);
  }
  final api = ApiService();
  final auth = AuthProvider(AuthService(), SecureStorageService());
  final products = ProductProvider(api);
  final cart = CartProvider(storage: storage);
  // Корзина хранит копию товара на момент добавления. После загрузки
  // каталога обновляем в ней фото, цену и остаток на актуальные.
  products.addListener(() {
    if (products.state == LoadState.success) {
      cart.syncWith(products.products);
    }
  });
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              ThemeProvider(isDark: storage.isDarkTheme, storage: storage),
        ),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: products),
        ChangeNotifierProvider.value(value: cart),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(storage: storage),
        ),
        ChangeNotifierProvider(create: (_) => OrderProvider(storage: storage)),
      ],
      child: const NarxozStoreApp(),
    ),
  );
  // Сессию восстанавливаем уже после первого кадра: защищённое хранилище
  // может отвечать медленно, и это не должно задерживать запуск.
  try {
    await auth.restore().timeout(const Duration(seconds: 3));
  } catch (_) {
    // Без сессии приложение работает как гостевое.
  }
}
