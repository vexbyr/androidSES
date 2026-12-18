import 'package:flutter/material.dart';

/// Базовый URL Firebase Realtime Database.
const String kApiBaseUrl =
    'https://narxoz-store-default-rtdb.europe-west1.firebasedatabase.app';

/// Таймаут сетевых запросов.
const Duration kRequestTimeout = Duration(seconds: 10);

/// Палитра «Campus Streetwear»: красный Нархоз, тёплый бежевый, почти чёрный.
const Color kBrandColor = Color(0xFFC8102E);
const Color kBeige = Color(0xFFF3EDE4);
const Color kInk = Color(0xFF141414);

/// Жёлтый для бейджа скидки и звёзд рейтинга: читается в обеих темах.
const Color kAccentYellow = Color(0xFFFFC233);

/// Шрифты лежат в assets/fonts (без сети, работают офлайн).
const String kFontDisplay = 'Unbounded';
const String kFontBody = 'Manrope';

/// Ключи SharedPreferences.
const String kPrefsTheme = 'theme_mode';
const String kPrefsCart = 'cart_items';
const String kPrefsFavorites = 'favorite_ids';
const String kPrefsOrders = 'orders';

/// Доставка: бесплатно от 20 000 ₸, иначе фиксированная цена.
const double kFreeDeliveryFrom = 20000;
const double kDeliveryFee = 1500;

/// Адрес самовывоза в кампусе.
const String kPickupAddress = 'Самовывоз в кампусе, Джандосова 55';

/// Web API Key проекта Firebase (нужен для входа через Firebase Auth REST).
const String kFirebaseWebApiKey = 'AIzaSyAdvcjJwzcDjlmh8vQs3Pzi6jBlpGSNnt0';

/// Показывается в «О приложении». Держим в синхроне с version в pubspec.yaml.
const String kAppVersion = '1.1.0';
const String kRepoUrl = 'https://github.com/vexbyr/androidSES';
