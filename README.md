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

## Бэкенд

Приложение работает с облаком Google Firebase по REST, без SDK:

- **Firebase Realtime Database REST API** — каталог. Базовый URL лежит в `kApiBaseUrl` (`lib/utils/constants.dart`).
  - `GET /products.json` — все товары. Ответ — Map `{ "nx001": {...} }`, а не список; `null` означает пустую базу.
  - `GET /products/{id}.json` — один товар; `null` показывается как «Товар не найден».
  - `GET /products.json?orderBy="category"&equalTo="apparel"` — фильтр по категории на сервере
    (в правилах задан `.indexOn: ["category"]`; запрос собирается через `Uri.https` с `queryParameters`).
  - `GET /categories.json` — категории для чипов.
- **Firebase Auth REST API** — вход по email и паролю:
  `POST https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=<Web API Key>`.
  `idToken` сохраняется в `flutter_secure_storage`, ключ лежит в `kFirebaseWebApiKey`.
- Файлы `backend/`: `narxoz_store_db.json` — данные для импорта в Realtime Database,
  `database.rules.json` — правила (чтение только `products` и `categories`, запись закрыта, индекс по `category`).
- Фото товаров грузятся через `cached_network_image`: кэш на диске, плейсхолдер на время загрузки, значок при ошибке.

Фото: Unsplash (Unsplash License).

Весь сетевой код находится в `ApiService` и `AuthService`. Таймаут запросов — 10 секунд,
ошибки сети превращаются в понятные сообщения.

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
