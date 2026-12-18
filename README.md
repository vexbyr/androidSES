# Narxoz Store

Мобильный магазин мерча и услуг университета Нархоз (Алматы): одежда, аксессуары, канцелярия и услуги кампуса.
Flutter, платформа Android. Цены в тенге (₸), брендовый цвет `#C8102E`, интерфейс на русском.

| Каталог | Товар | Корзина |
|---|---|---|
| ![Каталог](docs/screenshots/home.png) | ![Товар](docs/screenshots/product.png) | ![Корзина](docs/screenshots/cart.png) |

| Оформление | Избранное | Профиль |
|---|---|---|
| ![Оформление](docs/screenshots/checkout.png) | ![Избранное](docs/screenshots/favorites.png) | ![Профиль](docs/screenshots/profile.png) |

| Тёмная тема | Товар (тёмная) | Нет сети |
|---|---|---|
| ![Тёмная тема](docs/screenshots/dark_theme.png) | ![Товар в тёмной теме](docs/screenshots/dark_product.png) | ![Нет сети](docs/screenshots/offline_error.png) |

Планшет: каталог и экран товара в две колонки.

![Планшет: каталог](docs/screenshots/tablet_home.png)

![Планшет: товар](docs/screenshots/tablet.png)

## Возможности

- Каталог из 25 товаров: адаптивная сетка, pull-to-refresh, постраничная подгрузка по 10 штук.
- Поиск по названию и описанию с debounce 400 мс, фильтр по категориям (чипы).
- Карточка товара: Hero-анимация фото, карусель `PageView` с индикатором-точками, выбор размера,
  бейдж скидки при наличии `oldPrice`, пометка «Нет в наличии» при `stock == 0`.
- Корзина: +/−, удаление свайпом с «Отменить», размер, скидка, доставка (бесплатно от 20 000 ₸) с прогресс-баром, итог в ₸.
  Бейдж с количеством в нижней навигации и в AppBar товара обновляется мгновенно и «подпрыгивает».
- Оформление заказа: имя, телефон, самовывоз или доставка, валидация формы; экран «Заказ оформлен» с номером;
  история заказов в профиле.
- Избранное. Корзина, избранное, заказы и тема сохраняются на диск и переживают перезапуск.
- Тёмная и светлая тема, переключатель в профиле; тема читается до `runApp()`.
- Три состояния на каждом сетевом экране: загрузка, контент, ошибка с кнопкой «Повторить». Таймаут запросов 10 с.
- Бонус: вход по email и паролю (Firebase Auth REST), токен в `flutter_secure_storage`;
  deep link `narxoz://store/product/:id`; иконка приложения и splash-экран.

## Дизайн

Стиль «Campus Streetwear»: крупная гротескная типографика, тёплый беж и фирменный красный.

| Токен | Светлая тема | Тёмная тема |
|---|---|---|
| Акцент (primary) | `#C8102E` | `#FF4D5E` |
| Фон | `#FAF7F2` (беж) | `#141414` (графит) |
| Текст | `#141414` | `#F3EDE4` |
| Бейдж скидки | `#FFC233` | `#FFC233` |

- Шрифты лежат в `assets/fonts` (лицензия SIL OFL): **Unbounded** для заголовков и цен, **Manrope** для текста.
  В Manrope нет знака ₸, поэтому цены набраны Unbounded. Интернет для шрифтов не нужен.
- Тема собрана в `lib/utils/app_theme.dart`: `ColorScheme.fromSeed` с ручной донастройкой цветов,
  скругления 18–24, размеры текста только через `textTheme`, без фиксированной высоты у текста.
- Главная: приветствие, поиск, промо-карусель с автопрокруткой (5 с), чипы категорий с иконками, «Хиты», skeleton при загрузке.
- Карточка: фото на светлой подложке, сердечко, бейдж «−N%», быстрое «+» в корзину, сжатие до 0.97 при нажатии.
- Товар: полноэкранная карусель, звёзды рейтинга, «Осталось N шт.», анимированные чипы размеров,
  «Читать далее», «С этим покупают», закреплённая панель с ценой и «В корзину».
- Анимации: переходы страниц (slide + fade), `AnimatedSwitcher` между загрузкой, контентом и ошибкой,
  появление карточек лесенкой, «прыжок» бейджа корзины, галочка на экране «Заказ оформлен».
- Иконка: буква N в красном круге; сплэш в цвете `#C8102E`.
- Фото товаров: Unsplash (Unsplash License).

## Архитектура

```
lib/
  main.dart            только инициализация и runApp
  app.dart             MaterialApp.router, светлая и тёмная темы
  models/              Product, CartItem, Order (fromJson / toJson)
  services/            ApiService (http), StorageService (shared_preferences),
                       SecureStorageService (токен), AuthService (вход)
  providers/           ProductProvider, CartProvider, FavoritesProvider,
                       OrderProvider, ThemeProvider, AuthProvider, LoadState
  screens/             home/, product_detail/, cart/, checkout/, orders/,
                       favorites/, profile/
  widgets/             ProductCard, CartBadge, ErrorView, LoadingView, EmptyState,
                       QuantityStepper, ImageCarousel, PromoCarousel, Skeleton,
                       CategoryChips, FavoriteButton, StateSwitcher, MainShell
  router/              app_router.dart (go_router + deep link)
  utils/               constants.dart, debouncer.dart, format.dart,
                       app_theme.dart, validators.dart
test/                  unit-тесты моделей, сервисов и провайдеров
integration_test/      сценарии на эмуляторе
backend/               JSON базы и правила Firebase Realtime Database
```

Поток данных:

```
Firebase / JSON  →  ApiService  →  ProductProvider (LoadState)  →  экраны (context.watch / select)
                                                ▲
 действие пользователя → onPressed → context.read<…Provider>() → notifyListeners → перерисовка
 CartProvider / FavoritesProvider / OrderProvider / ThemeProvider ⇄ StorageService ⇄ SharedPreferences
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
| Оформление заказа | `CheckoutScreen` (`Form` + `Validators`), `OrderProvider`, `OrdersScreen` |
| Сохранение данных | `StorageService` (корзина, избранное, заказы, тема) |
| Тема до `runApp` | `main.dart`, `ThemeProvider` |
| Тесты | `test/`, `integration_test/` |
| Бонус | `AuthService`, `SecureStorageService`, deep link, иконка и splash |
