import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Хранилище читаем до runApp: корзина и тема готовы к первому кадру.
  final storage = await StorageService.create();
  final api = ApiService();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              ThemeProvider(isDark: storage.isDarkTheme, storage: storage),
        ),
        ChangeNotifierProvider(create: (_) => ProductProvider(api)),
        ChangeNotifierProvider(create: (_) => CartProvider(storage: storage)),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(storage: storage),
        ),
      ],
      child: const NarxozStoreApp(),
    ),
  );
}
