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

/// Web API Key проекта Firebase (нужен для входа через Firebase Auth REST).
const String kFirebaseWebApiKey = 'AIzaSyAdvcjJwzcDjlmh8vQs3Pzi6jBlpGSNnt0';
