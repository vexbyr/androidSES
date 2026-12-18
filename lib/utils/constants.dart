import 'package:flutter/material.dart';

/// Базовый URL Firebase Realtime Database (вида https://PROJECT-default-rtdb.REGION.firebasedatabase.app).
/// Пока пустой: тогда ApiService берёт ту же базу из JSON-файла в репозитории.
/// Чтобы переключиться на Firebase, достаточно вписать URL сюда.
const String kApiBaseUrl = '';

/// Временный источник данных: тот же JSON, что импортируется в Firebase.
const String kFallbackDbUrl =
    'https://raw.githubusercontent.com/vexbyr/androidSES/main/backend/narxoz_store_db.json';

/// Таймаут сетевых запросов.
const Duration kRequestTimeout = Duration(seconds: 10);

/// Брендовый цвет Нархоз.
const Color kBrandColor = Color(0xFFB71C1C);

/// Ключи SharedPreferences.
const String kPrefsTheme = 'theme_mode';
const String kPrefsCart = 'cart_items';
const String kPrefsFavorites = 'favorite_ids';

/// Web API Key проекта Firebase (Project settings → General). Нужен только для входа.
/// Пока пустой: экран входа сообщает, что вход не настроен.
const String kFirebaseWebApiKey = '';
