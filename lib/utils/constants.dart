import 'package:flutter/material.dart';

/// Базовый URL Firebase Realtime Database.
const String kApiBaseUrl =
    'https://narxoz-store-default-rtdb.europe-west1.firebasedatabase.app';

/// Таймаут сетевых запросов.
const Duration kRequestTimeout = Duration(seconds: 10);

/// Брендовый цвет Нархоз.
const Color kBrandColor = Color(0xFFB71C1C);

/// Ключи SharedPreferences.
const String kPrefsTheme = 'theme_mode';
const String kPrefsCart = 'cart_items';
const String kPrefsFavorites = 'favorite_ids';

/// Web API Key проекта Firebase (нужен для входа через Firebase Auth REST).
const String kFirebaseWebApiKey = 'AIzaSyAdvcjJwzcDjlmh8vQs3Pzi6jBlpGSNnt0';
