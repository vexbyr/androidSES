# Narxoz Store

Мобильный магазин мерча и услуг университета Нархоз (Алматы): одежда, аксессуары, канцелярия и услуги кампуса.
Flutter, платформа Android. Цены в тенге (₸), брендовый цвет `#B71C1C`, интерфейс на русском.

| Каталог | Товар | Корзина |
|---|---|---|
| ![Каталог](docs/screenshots/home.png) | ![Товар](docs/screenshots/product.png) | ![Корзина](docs/screenshots/cart.png) |

| Избранное | Тёмная тема | Нет сети |
|---|---|---|
| ![Избранное](docs/screenshots/favorites.png) | ![Тёмная тема](docs/screenshots/dark_theme.png) | ![Ошибка](docs/screenshots/offline_error.png) |

Планшет: экран товара перестраивается в две колонки.

![Планшет](docs/screenshots/tablet.png)

## Возможности

- Каталог из 25 товаров: адаптивная сетка, pull-to-refresh, постраничная подгрузка по 10 штук.
- Поиск по названию и описанию с debounce 400 мс, фильтр по категориям (чипы).
- Карточка товара: Hero-анимация фото, карусель `PageView` с индикатором-точками, выбор размера,
  бейдж скидки при наличии `oldPrice`, пометка «Нет в наличии» при `stock == 0`.
- Корзина: +/−, удаление, размер, итог в ₸. Бейдж с количеством в нижней навигации и в AppBar товара обновляется мгновенно.
- Избранное. Корзина, избранное и тема сохраняются на диск и переживают перезапуск.
- Тёмная и светлая тема, переключатель в настройках; тема читается до `runApp()`.
- Три состояния на каждом сетевом экране: загрузка, контент, ошибка с кнопкой «Повторить». Таймаут запросов 10 с.
- Бонус: вход по email и паролю (Firebase Auth REST), токен в `flutter_secure_storage`;
  deep link `narxoz://store/product/:id`; иконка приложения и splash-экран.

## Архитектура

```
lib/
  main.dart            только инициализация и runApp
  app.dart             MaterialApp.router, светлая и тёмная темы
  models/              Product, CartItem (fromJson / toJson)
  services/            ApiService (http), StorageService (shared_preferences),
                       SecureStorageService (токен), AuthService (вход)
  providers/           ProductProvider, CartProvider, FavoritesProvider,
                       ThemeProvider, AuthProvider, LoadState
  screens/             home/, product_detail/, cart/, favorites/, settings/
  widgets/             ProductCard, CartBadge, ErrorView, LoadingView,
                       QuantityStepper, ImageCarousel, FavoriteButton, MainShell
  router/              app_router.dart (go_router + deep link)
  utils/               constants.dart, debouncer.dart, format.dart
test/                  unit-тесты моделей, сервисов и провайдеров
integration_test/      сценарии на эмуляторе
backend/               JSON базы и правила Firebase Realtime Database
```

Поток данных:

```
Firebase / JSON  →  ApiService  →  ProductProvider (LoadState)  →  экраны (context.watch / select)
                                                ▲
 действие пользователя → onPressed → context.read<…Provider>() → notifyListeners → перерисовка
 CartProvider / FavoritesProvider / ThemeProvider ⇄ StorageService ⇄ SharedPreferences
```

- Состояние: `provider` (`ChangeNotifier` + `MultiProvider`). `watch` и `select` только в `build`, `read` только в обработчиках.
- Навигация: `go_router`, `StatefulShellRoute` для нижней навигации; `/product/:id` открывается поверх неё.
- Весь сетевой доступ только в `ApiService`.

## Источник данных

`kApiBaseUrl` в `lib/utils/constants.dart` — URL Firebase Realtime Database.
Пока он пустой, `ApiService` читает тот же JSON из репозитория (`backend/narxoz_store_db.json`).
Чтобы переключиться на Firebase, импортируйте `backend/narxoz_store_db.json`, загрузите
`backend/database.rules.json` и впишите URL в `kApiBaseUrl`. Для входа добавьте Web API Key в `kFirebaseWebApiKey`.

## Как запустить

```bash
flutter pub get
flutter run                      # на эмуляторе или устройстве Android
flutter test                     # unit-тесты
flutter test integration_test    # integration-тесты (нужен запущенный эмулятор)
```

Проверка deep link:

```bash
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/nx002"
```

## Рубрика: где что закрыто

| Пункт | Где |
|---|---|
| Структура проекта | `lib/` по слоям, без монолита |
| Парсинг JSON | `Product.fromJson` (`as num`, значения по умолчанию), Firebase Map вместо списка |
| 3 состояния UI | `LoadState` + `LoadingView` / `ErrorView` |
| Hero, карусель, точки | `ProductCard`, `ImageCarousel` |
| Pull-to-refresh, пагинация | `HomeScreen` |
| Поиск с debounce | `Debouncer`, `ProductProvider.filteredProducts` |
| Корзина и бейдж | `CartProvider`, `CartBadge` |
| Сохранение данных | `StorageService` (корзина, избранное, тема) |
| Тема до `runApp` | `main.dart`, `ThemeProvider` |
| Тесты | `test/`, `integration_test/` |
| Бонус | `AuthService`, `SecureStorageService`, deep link, иконка и splash |
